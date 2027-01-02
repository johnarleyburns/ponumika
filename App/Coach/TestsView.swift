import Observation
import PonumikaCore
import SwiftUI

/// Your test results, kept in one file on this device.
@MainActor @Observable
final class TestStore {
    static let shared = TestStore()
    private(set) var log = TestLog()
    private(set) var notice: String?
    @ObservationIgnored private let url: URL

    private init() {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        url = dir.appendingPathComponent("tests.json")
        guard let data = try? Data(contentsOf: url) else { return }
        if let loaded = try? JSONDecoder().decode(TestLog.self, from: data) {
            log = loaded
        } else {
            // Kept under another name, never overwritten.
            let backup = dir.appendingPathComponent("tests.unreadable-\(Int(Date().timeIntervalSince1970)).json")
            try? FileManager.default.moveItem(at: url, to: backup)
            notice = "Your results could not be read. They were kept as \(backup.lastPathComponent)."
        }
    }

    func add(_ value: Double, to t: FitnessTest) { log.add(TestResult(at: Date(), value: value), to: t); write() }
    func remove(_ id: String, from t: FitnessTest) { log.remove(id: id, from: t); write() }

    private func write() {
        do { try JSONEncoder().encode(log).write(to: url, options: .atomic); notice = nil }
        catch { notice = "Could not save: \(error.localizedDescription)" }
    }
}

private func shown(_ value: Double, _ t: FitnessTest, _ weight: WeightUnit) -> String {
    t == .oneRepMax ? "\(weight.display(pounds: value).formatted()) \(weight.title)" : "\(value.formatted(.number.precision(.fractionLength(0...1)))) \(t.unit)"
}

struct TestsView: View {
    @State private var store = TestStore.shared
    @AppStorage("units.weight") private var unitRaw = WeightUnit.lb.rawValue
    private var weight: WeightUnit { WeightUnit(rawValue: unitRaw) ?? .lb }

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    ForEach(FitnessTest.allCases) { t in
                        NavigationLink { TestView(test: t) } label: {
                            HStack {
                                Text(t.title)
                                Spacer()
                                if let last = store.log.results(t).last {
                                    Text(shown(last.value, t, weight)).foregroundStyle(.secondary).monospacedDigit()
                                }
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                } footer: {
                    Text("Optional checks you can repeat. Compare a result only with your own earlier ones.")
                }
                if let notice = store.notice { Section { CautionLine(text: notice, tokens: tk) } }
            }
            .font(tk.body)
            .navigationTitle("Tests")
        }
    }
}

struct TestView: View {
    let test: FitnessTest
    @State private var store = TestStore.shared
    @State private var result = ""
    @State private var reps = ""
    @State private var removing: TestResult?
    @FocusState private var typing: Bool
    @AppStorage("units.weight") private var unitRaw = WeightUnit.lb.rawValue
    private var weight: WeightUnit { WeightUnit(rawValue: unitRaw) ?? .lb }

    private func number(_ text: String) -> Double? {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        return f.number(from: text)?.doubleValue ?? Double(text)
    }

    /// What Save keeps, in the stored unit.
    private var value: Double? {
        guard let n = number(result), n > 0 else { return nil }
        guard test == .oneRepMax else { return n }
        return Int(reps).flatMap { FitnessTest.oneRepMax(weight: weight.pounds(fromDisplay: n), reps: $0) }
    }

    var body: some View {
        withTokens { tk in
            let all = store.log.results(test)
            List {
                Section {
                    Text(test.how)
                    if test.isAllOut {
                        CautionLine(text: "All-out effort. Ask your doctor first if you have a heart condition, or have not trained hard lately.", tokens: tk)
                    }
                    if all.count > 1 { trend(all, tk) }
                    if let days = store.log.daysToRetest(test, now: Date()) {
                        Text(days > 0 ? "Worth doing again in about \(days) \(days == 1 ? "day" : "days")." : "A good time to do it again.")
                            .foregroundStyle(.secondary)
                    }
                }
                Section("New result") {
                    LabeledContent(test == .oneRepMax ? "Weight (\(weight.title))" : test.unit.capitalized) {
                        TextField("0", text: $result).keyboardType(.decimalPad).multilineTextAlignment(.trailing).focused($typing)
                    }
                    if test == .oneRepMax {
                        LabeledContent("Reps, 1 to 10") {
                            TextField("0", text: $reps).keyboardType(.numberPad).multilineTextAlignment(.trailing).focused($typing)
                        }
                        if let value { LabeledContent("Estimated 1-rep max", value: shown(value, test, weight)) }
                    }
                    Button("Save result") {
                        guard let value else { return }
                        store.add(value, to: test)
                        result = ""
                        reps = ""
                        typing = false
                    }
                    .disabled(value == nil)
                }
                if !all.isEmpty {
                    Section("Results") {
                        ForEach(all.reversed()) { r in
                            LabeledContent(r.at.formatted(date: .abbreviated, time: .omitted), value: shown(r.value, test, weight))
                                .swipeActions { Button("Delete", role: .destructive) { removing = r } }
                        }
                    }
                }
                Section {
                    if let s = test.source, let url = s.url { Link(s.title, destination: url) }
                    else { Text("No source yet").foregroundStyle(.secondary) }
                }
            }
            .font(tk.body)
            .navigationTitle(test.title)
            .navigationBarTitleDisplayMode(.inline)
            .confirmationDialog("Delete this result?", isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }),
                                titleVisibility: .visible) {
                Button("Delete", role: .destructive) { if let removing { store.remove(removing.id, from: test) } }
            }
        }
    }

    private func trend(_ all: [TestResult], _ tk: Tokens) -> some View {
        let last = all.suffix(12)
        let top = last.map(\.value).max() ?? 1
        return HStack(alignment: .bottom, spacing: Space.s1) {
            ForEach(Array(last)) { r in
                RoundedRectangle(cornerRadius: Space.s1, style: .continuous).fill(tk.accent)
                    .frame(maxWidth: 28).frame(height: max(8, 56 * r.value / top))
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement()
        .accessibilityLabel("Trend")
        .accessibilityValue("From \(shown(last.first?.value ?? 0, test, weight)) to \(shown(last.last?.value ?? 0, test, weight))")
    }
}
