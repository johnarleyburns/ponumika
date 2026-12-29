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
                Text(entry.name).font(tk.title).foregroundStyle(.white).padding(.top, Space.s4)
                StickFigureView(pose: .pose(for: entry.figure)).frame(maxHeight: 200)
                Text("How long?").font(tk.captionStrong).foregroundStyle(.white.opacity(0.85))
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: Space.s2)], spacing: Space.s2) {
                    ForEach(RunSetup.choices(for: entry.id), id: \.self) { c in
                        Button { choice = c } label: {
                            Text(c.title).font(tk.bodyStrong)
                                .foregroundStyle(c == choice ? Color.black : Color.white)
                                .frame(maxWidth: .infinity, minHeight: tk.compactHeight)
                                .background(c == choice ? Color.white : Color.white.opacity(0.18), in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(c == choice ? .isSelected : [])
                    }
                }
                Spacer(minLength: 0)
                Button { start(choice) } label: {
                    Text("Start").font(tk.bodyStrong).foregroundStyle(.black)
                        .frame(maxWidth: .infinity, minHeight: tk.ctaHeight)
                        .background(.white, in: Capsule())
                }
                .buttonStyle(.plain)
                Button("Close") { dismiss() }.font(tk.caption).foregroundStyle(.white.opacity(0.8))
            }
            .padding(.horizontal, Space.s4)
            .padding(.bottom, Space.s3)
            .frame(maxWidth: tk.contentWidth)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                LinearGradient(colors: [Color(hex: entry.gradient.top), Color(hex: entry.gradient.bottom)],
                               startPoint: .top, endPoint: .bottom).ignoresSafeArea())
        }
    }
}
