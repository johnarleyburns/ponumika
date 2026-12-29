import SwiftUI
import PonumikaCore

/// Today: a greeting, one suggestion with a single Start button, then every
/// activity as a large square tile in its fixed order under four headings.
struct TodayView: View {
    let history: HistoryStore
    @State private var selectedID = "str"
    @State private var running: RunPlan?

    private var columns: [GridItem] {
        let gap = Space.s3
        return [GridItem(.flexible(), spacing: gap), GridItem(.flexible(), spacing: gap)]
    }

    var body: some View {
        withTokens { tk in
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s4) {
                    header(tk)
                    if let entry = ActivityCatalog.entry(id: selectedID) {
                        HeroCard(entry: entry, tokens: tk) { running = RunPlan(entry: entry) }
                    }
                    ForEach(ActivityCatalog.groups) { section in
                        Text(section.group.title.uppercased())
                            .font(tk.captionStrong)
                            .foregroundStyle(.secondary)
                            .padding(.top, Space.s2)
                            .accessibilityAddTraits(.isHeader)
                        LazyVGrid(columns: columns, spacing: Space.s3) {
                            ForEach(section.entries) { entry in
                                ActivityTile(entry: entry, tokens: tk) { selectedID = entry.id }
                            }
                        }
                    }
                }
                .padding(.horizontal, Space.s4)
                .padding(.bottom, Space.s6)
                .frame(maxWidth: tk.contentWidth)
                .frame(maxWidth: .infinity)
            }
            .fullScreenCover(item: $running) { plan in
                RunDestination(plan: plan, history: history)
            }
        }
    }

    private func header(_ tk: Tokens) -> some View {
        let now = Date()
        let hour = Calendar.current.component(.hour, from: now)
        return VStack(alignment: .leading, spacing: Space.s1) {
            Text(now, format: .dateTime.weekday(.wide).month(.wide).day())
                .font(tk.caption)
                .foregroundStyle(.secondary)
            Text(Greeting.text(hour: hour))
                .font(tk.title)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, Space.s4)
    }
}

/// The one suggestion with its single Start button.
private struct HeroCard: View {
    let entry: CatalogEntry
    let tokens: Tokens
    let start: () -> Void

    var body: some View {
        VStack(spacing: Space.s3) {
            StickFigureView(pose: .pose(for: entry.figure))
                .frame(height: 150)
            Text(entry.name)
                .font(tokens.title)
                .foregroundStyle(.white)
            Button(action: start) {
                Text("Start")
                    .font(tokens.bodyStrong)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity, minHeight: tokens.ctaHeight)
                    .background(.white, in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Start \(entry.name)")
        }
        .padding(Space.s4)
        .background(
            LinearGradient(colors: [Color(hex: entry.gradient.top), Color(hex: entry.gradient.bottom)],
                           startPoint: .top, endPoint: .bottom),
            in: RoundedRectangle(cornerRadius: tokens.cardRadius, style: .continuous))
    }
}

private struct ActivityTile: View {
    let entry: CatalogEntry
    let tokens: Tokens
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .bottomLeading) {
                LinearGradient(colors: [Color(hex: entry.gradient.top), Color(hex: entry.gradient.bottom)],
                               startPoint: .top, endPoint: .bottom)
                StickFigureView(pose: .pose(for: entry.figure))
                    .padding(.horizontal, Space.s3)
                    .padding(.top, Space.s3)
                    .padding(.bottom, Space.s6)
                LinearGradient(colors: [.clear, .black.opacity(0.45)], startPoint: .center, endPoint: .bottom)
                Text(entry.name)
                    .font(tokens.bodyStrong)
                    .foregroundStyle(.white)
                    .padding(Space.s3)
            }
            .aspectRatio(1, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: tokens.cardRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(entry.name)
        .accessibilityHint(entry.summary)
    }
}
