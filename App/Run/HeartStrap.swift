import CoreBluetooth
import Observation
import PonumikaCore
import SwiftUI

/// A Bluetooth heart-rate strap (the standard Heart Rate service). Bluetooth is only
/// touched, and permission only asked for, once you look for a strap or use a paired one.
///
/// The central runs on the main queue, so its delegate calls arrive on the main actor.
@MainActor @Observable
final class HeartStrap: NSObject {
    static let shared = HeartStrap()

    struct Found: Identifiable, Equatable { let id: UUID; let name: String }
    enum Status: Equatable { case idle, searching, connecting, connected, bluetoothOff, notAllowed }

    private(set) var status = Status.idle
    private(set) var found: [Found] = []
    private(set) var battery: Int?
    private(set) var liveBPM: Int?
    private(set) var pairedName: String?

    @ObservationIgnored private var central: CBCentralManager?
    @ObservationIgnored private var strap: CBPeripheral?
    @ObservationIgnored private var wantsSearch = false
    @ObservationIgnored private var wantsStrap = false

    private static var heartService: CBUUID { CBUUID(string: "180D") }
    private static var heartValue: CBUUID { CBUUID(string: "2A37") }
    private static var batteryService: CBUUID { CBUUID(string: "180F") }
    private static var batteryValue: CBUUID { CBUUID(string: "2A19") }

    private override init() {
        super.init()
        pairedName = UserDefaults.standard.string(forKey: "strap.name")
    }

    private var pairedID: UUID? {
        UserDefaults.standard.string(forKey: "strap.id").flatMap(UUID.init(uuidString:))
    }

    var isPaired: Bool { pairedName != nil && pairedID != nil }

    private func wake() {
        if central == nil { central = CBCentralManager(delegate: self, queue: .main) } else { proceed() }
    }

    func search() {
        found = []
        wantsSearch = true
        wake()
    }

    func stopSearching() {
        wantsSearch = false
        central?.stopScan()
        if status == .searching { status = .idle }
    }

    func pair(_ new: Found) {
        disconnect()
        UserDefaults.standard.set(new.id.uuidString, forKey: "strap.id")
        UserDefaults.standard.set(new.name, forKey: "strap.name")
        pairedName = new.name
        connect()
    }

    func forget() {
        disconnect()
        UserDefaults.standard.removeObject(forKey: "strap.id")
        UserDefaults.standard.removeObject(forKey: "strap.name")
        pairedName = nil
        battery = nil
    }

    func connect() {
        guard isPaired else { return }
        wantsStrap = true
        wake()
    }

    func disconnect() {
        wantsStrap = false
        let old = strap
        strap = nil // on purpose, so nothing tries to reconnect it
        if let old { central?.cancelPeripheralConnection(old) }
        liveBPM = nil
        if status == .connected || status == .connecting { status = .idle }
    }

    /// Does what was asked for, once Bluetooth is on.
    private func proceed() {
        guard let central, central.state == .poweredOn else { return }
        if wantsStrap, strap == nil, let id = pairedID {
            if let known = central.retrievePeripherals(withIdentifiers: [id]).first {
                attach(known)
            } else {
                // Not seen since the phone restarted: look for it.
                central.scanForPeripherals(withServices: [Self.heartService])
            }
        }
        if wantsSearch {
            if strap == nil { status = .searching }
            central.scanForPeripherals(withServices: [Self.heartService])
        }
    }

    /// A connection request never times out: a strap that is put on later joins then.
    private func attach(_ peripheral: CBPeripheral) {
        strap = peripheral
        peripheral.delegate = self
        status = .connecting
        central?.connect(peripheral)
    }
}

extension HeartStrap: @preconcurrency CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            status = .idle
            proceed()
        case .poweredOff:
            strap = nil
            liveBPM = nil
            status = .bluetoothOff
        case .unauthorized: status = .notAllowed
        default: break
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any], rssi RSSI: NSNumber) {
        let name = peripheral.name ?? advertisementData[CBAdvertisementDataLocalNameKey] as? String ?? "Heart-rate strap"
        let new = Found(id: peripheral.identifier, name: name)
        if !found.contains(where: { $0.id == new.id }) { found.append(new) }
        if wantsStrap, strap == nil, new.id == pairedID {
            if !wantsSearch { central.stopScan() }
            attach(peripheral)
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        guard peripheral.identifier == strap?.identifier else { return }
        status = .connected
        peripheral.discoverServices([Self.heartService, Self.batteryService])
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        // Lost contact: ask again until it is back. One let go on purpose stays away.
        guard wantsStrap, peripheral.identifier == strap?.identifier else { return }
        liveBPM = nil
        attach(peripheral)
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        guard wantsStrap, peripheral.identifier == strap?.identifier else { return }
        attach(peripheral)
    }
}

extension HeartStrap: @preconcurrency CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        for service in peripheral.services ?? [] {
            peripheral.discoverCharacteristics([Self.heartValue, Self.batteryValue], for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        for c in service.characteristics ?? [] {
            if c.uuid == Self.heartValue { peripheral.setNotifyValue(true, for: c) }
            if c.uuid == Self.batteryValue { peripheral.readValue(for: c) }
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard peripheral.identifier == strap?.identifier, let data = characteristic.value else { return }
        if characteristic.uuid == Self.heartValue {
            liveBPM = HeartRateMeasurement.bpm(data)
            if let liveBPM { HeartRate.shared.reading(bpm: liveBPM, at: Date()) }
        } else if characteristic.uuid == Self.batteryValue, let first = data.first {
            battery = Int(first)
        }
    }
}

/// Find, check and forget a strap.
struct HeartStrapView: View {
    @State private var strap = HeartStrap.shared

    var body: some View {
        withTokens { tk in
            List {
                if let name = strap.pairedName {
                    Section("Paired") {
                        LabeledContent(name, value: line)
                        if let battery = strap.battery { LabeledContent("Battery", value: "\(battery)%") }
                        Button("Forget this strap", role: .destructive) { strap.forget() }
                    }
                }
                Section {
                    ForEach(strap.found.filter { $0.name != strap.pairedName }) { f in
                        Button(f.name) { strap.pair(f) }
                    }
                    if strap.status == .bluetoothOff {
                        Text("Bluetooth is off.").foregroundStyle(.secondary)
                    } else if strap.status == .notAllowed {
                        Text("Ponumika may not use Bluetooth. Allow it in Settings, Privacy and Security, Bluetooth.")
                            .foregroundStyle(.secondary)
                    } else {
                        HStack(spacing: Space.s2) { ProgressView(); Text("Looking for straps").foregroundStyle(.secondary) }
                    }
                } header: {
                    Text("Nearby")
                } footer: {
                    Text("Put the strap on first; most only turn on against skin. It is used instead of the Apple Watch.")
                }
            }
            .font(tk.body)
            .navigationTitle("Heart-rate strap")
            .onAppear { strap.search(); strap.connect() }
            .onDisappear { strap.stopSearching(); strap.disconnect() }
        }
    }

    private var line: String {
        if let bpm = strap.liveBPM { return "\(bpm) bpm" }
        return strap.status == .connected ? "Connected" : "Not connected"
    }
}
