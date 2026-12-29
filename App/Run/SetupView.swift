import SwiftUI
import PonumikaCore

/// Before a run: how long? One choice and one Start. Everything else about the
/// run stays out of the way.
struct SetupView: View {
    let entry: CatalogEntry
    let start: (LengthChoice) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var choice: LengthChoice

    init(entry: CatalogEntry, start: @escaping (LengthChoice) -> Void) {
        self.entry = entry
        self.start = start
        _choice = State(initialValue: RunSetup.defaultChoice(for: entry.id))
    }

    var body: some View {
        withTokens { tk in
            VStack(spacing: Space.s4) {
                Text(entry.name).font(tk.title).foregroundStyle(tk.onGradient).padding(.top, Space.s4)
                    .accessibilityAddTraits(.isHeader)
                StickFigureView(pose: .pose(for: entry.figure)).frame(maxHeight: 200)
                Text("How long?").font(tk.captionStrong).accessibilityAddTraits(.isHeader).foregroundStyle(tk.onGradientSecondary)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 96 * tk.scale), spacing: Space.s2)], spacing: Space.s2) {
                    ForEach(RunSetup.choices(for: entry.id), id: \.self) { c in
                        ChoiceChip(title: c.title, selected: c == choice, tokens: tk) { choice = c }
                    }
                }
                Spacer(minLength: 0)
                PrimaryButton(title: "Start", label: "Start \(entry.name), \(choice.title)", tokens: tk) { start(choice) }
                QuietButton(title: "Close", tokens: tk) { dismiss() }
            }
            .padding(.horizontal, Space.s4)
            .padding(.bottom, Space.s3)
            .frame(maxWidth: tk.contentWidth)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(ActivityBackground(entry: entry, tokens: tk))
        }
    }
}
