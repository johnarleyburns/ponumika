import AVFoundation
import MediaPlayer
import Observation
import PonumikaCore
import SwiftUI

/// Live stations. Stop, not pause: live sound has no place to come back to.
@MainActor @Observable
final class RadioPlayer {
    static let shared = RadioPlayer()
    private(set) var added: [RadioStation] = []
    private(set) var station: RadioStation?
    private(set) var isPlaying = false
    private(set) var isLive = false
    private(set) var message: String?
    @ObservationIgnored private var player: AVPlayer?
    @ObservationIgnored private var ticker: Task<Void, Never>?
    @ObservationIgnored private var generation = 0
    var stations: [RadioStation] { RadioStation.builtIn + added }

    /// Spoken guidance and radio share the speaker.
    var volume: Float = 1 { didSet { player?.volume = volume } }

    private init() {
        if let data = UserDefaults.standard.data(forKey: "radio.stations") { added = (try? JSONDecoder().decode([RadioStation].self, from: data)) ?? [] }
        let last = UserDefaults.standard.string(forKey: "radio.last")
        station = stations.first { $0.id == last }
    }

    func toggle() {
        if isPlaying { stop() } else if let s = station ?? stations.first { play(s) }
    }

    func play(_ s: RadioStation) {
        NowListening.quiet(except: .radio)
        generation += 1
        let mine = generation
        station = s
        UserDefaults.standard.set(s.id, forKey: "radio.last")
        message = nil
        isPlaying = true
        isLive = false
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        SoundPlayer.shared.leavesSessionAlone = true
        RemoteControls.shared.use(.radio)
        Task {
            var address = s.url
            if RadioStation.isList(address) {
                let found = (try? await URLSession.shared.data(from: address)).flatMap { RadioStation.firstStream(inList: String(decoding: $0.0, as: UTF8.self)) }
                guard mine == generation else { return }
                guard let found else { return fail() }
                address = found
            }
            let p = AVPlayer(url: address)
            p.volume = volume
            player = p
            p.play()
            watch(mine)
            updateNowPlaying()
        }
    }

    private func fail() {
        stop()
        message = "This station cannot be reached now."
    }

    func stop() {
        generation += 1
        ticker?.cancel()
        ticker = nil
        player?.pause()
        player = nil
        guard isPlaying else { message = nil; return }
        isPlaying = false
        isLive = false
        message = nil
        SoundPlayer.shared.leavesSessionAlone = false
        updateNowPlaying()
    }

    private func watch(_ mine: Int) {
        ticker?.cancel()
        ticker = Task { [weak self] in
            var silent = 0
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard let self, !Task.isCancelled, mine == self.generation, let p = self.player else { return }
                let live = p.timeControlStatus == .playing
                if live != self.isLive { self.isLive = live; self.updateNowPlaying() }
                silent = live ? 0 : silent + 1
                if p.currentItem?.status == .failed || silent > 30 { return self.fail() }
                if p.timeControlStatus == .paused { return self.stop() } // a call, or headphones taken out
            }
        }
    }

    private func updateNowPlaying() {
        guard let station else { return }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: station.title,
            MPNowPlayingInfoPropertyIsLiveStream: true,
            MPNowPlayingInfoPropertyPlaybackRate: isLive ? 1.0 : 0
        ]
    }

    /// Returns false when the address cannot be used.
    func add(title: String, address: String) -> Bool {
        guard let url = PodcastDirectory.secureURL(address), !stations.contains(where: { $0.url == url }) else { return false }
        let name = title.trimmingCharacters(in: .whitespaces)
        added.append(RadioStation(title: name.isEmpty ? url.host() ?? "Station" : name, url: url))
        save()
        return true
    }

    func remove(_ s: RadioStation) {
        if station == s { stop(); station = nil }
        added.removeAll { $0.id == s.id }
        save()
    }

    private func save() { UserDefaults.standard.set(try? JSONEncoder().encode(added), forKey: "radio.stations") }
}

struct RadioView: View {
    @State private var radio = RadioPlayer.shared
    @State private var adding = false
    @State private var title = ""
    @State private var address = ""
    @State private var refused = false

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    ForEach(RadioStation.builtIn) { row($0, tk) }
                    ForEach(radio.added) { s in
                        row(s, tk).swipeActions { Button("Remove", role: .destructive) { radio.remove(s) } }
                    }
                    if let message = radio.message { CautionLine(text: message, tokens: tk) }
                } footer: {
                    Text("Live, straight from the station. Nothing passes through Parso, and nothing is recorded.")
                }
                Section {
                    Button { adding = true } label: { Label("Add a station", systemImage: "plus") }
                } footer: {
                    Text("Many stations publish a stream address on their website. It has to work over https.")
                }
            }
            .font(tk.body)
            .navigationTitle("Radio")
            .alert("Add a station", isPresented: $adding) {
                TextField("Name", text: $title)
                TextField("https://", text: $address).keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                Button("Add") {
                    if radio.add(title: title, address: address) { title = ""; address = "" } else { refused = true }
                }
                Button("Cancel", role: .cancel) {}
            }
            .alert("That address cannot be used", isPresented: $refused) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Type a full web address that is not in the list yet, such as https://example.org/stream.")
            }
        }
    }

    private func row(_ s: RadioStation, _ tk: Tokens) -> some View {
        let on = radio.isPlaying && radio.station == s
        return HStack {
            Button { if on { radio.stop() } else { radio.play(s) } } label: {
                HStack(spacing: Space.s3) {
                    Image(systemName: on ? "stop.circle.fill" : "play.circle").font(tk.title).foregroundStyle(tk.accent)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(s.title)
                        Text(on ? (radio.isLive ? "Live" : "Connecting") : s.detail.isEmpty ? s.url.host() ?? "" : s.detail)
                            .font(tk.caption).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .frame(minHeight: tk.tapTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(on ? "Stop \(s.title)" : "Play \(s.title)")
            if let page = s.page {
                Link(destination: page) {
                    Image(systemName: "info.circle").frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget)
                }
                .accessibilityLabel("About \(s.title)")
            }
        }
    }
}

/// The station on a run screen.
struct RadioBar: View {
    let tokens: Tokens
    @State private var radio = RadioPlayer.shared

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text(radio.station?.title ?? "Radio").font(tokens.body).lineLimit(1)
                Text(radio.message ?? (radio.isLive ? "Live" : radio.isPlaying ? "Connecting" : "Stopped"))
                    .font(tokens.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 0)
            Button { radio.toggle() } label: {
                Image(systemName: radio.isPlaying ? "stop.fill" : "play.fill")
                    .frame(minWidth: tokens.tapTarget, minHeight: tokens.tapTarget).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(radio.isPlaying ? "Stop radio" : "Play radio")
        }
        .padding(.leading, Space.s3)
        .frame(maxWidth: .infinity, minHeight: tokens.tapTarget, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
    }
}
