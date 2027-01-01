import SwiftUI
import PonumikaCore

/// Pieces every run screen shares, so yoga, boxing and strength look like the rest.

/// Back on the left, one short line on the right, and a thin progress bar.
struct RunTopBar<Trailing: View>: View {
    let progress: Double
    var title: String?
    let tokens: Tokens
    let back: () -> Void
    @ViewBuilder let trailing: Trailing

    var body: some View {
        VStack(spacing: Space.s1) {
            HStack {
                Button(action: back) {
                    Image(systemName: "chevron.left")
                        .frame(minWidth: tokens.tapTarget, minHeight: tokens.tapTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(tokens.accent)
                .accessibilityLabel("End")
                Spacer()
                if let title { Text(title).font(tokens.bodyStrong).monospacedDigit().lineLimit(1) }
                trailing.font(tokens.bodyStrong).monospacedDigit()
            }
            ProgressView(value: min(1, max(0, progress))).tint(tokens.accent).accessibilityHidden(true)
        }
    }
}

/// The moving figure on its activity's colour.
struct SceneCard: View {
    let entry: CatalogEntry
    let seconds: Double
    var height: CGFloat = 300
    let tokens: Tokens
    @AppStorage("run.cartoon") private var cartoon = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ActivityFigure(id: entry.figureID, seconds: reduceMotion || !cartoon ? 0 : seconds)
            .padding(.horizontal, Space.s1)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 110, maxHeight: height)
            .background(tokens.scene(for: entry),
                        in: RoundedRectangle(cornerRadius: tokens.cardRadius, style: .continuous))
    }
}

/// The one filled button, in the accent colour.
struct AccentButton: View {
    let title: String
    let tokens: Tokens
    var enabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(tokens.bodyStrong)
                .foregroundStyle(Color(.systemBackground))
                .frame(maxWidth: .infinity, minHeight: tokens.ctaHeight)
                .background(tokens.accent.opacity(enabled ? 1 : 0.4), in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }
}

/// A plain word under the main button.
struct PlainAction: View {
    let title: String
    let tokens: Tokens
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(tokens.body).foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: tokens.tapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// What comes next, in one quiet row.
struct NextRow: View {
    let title: String
    var detail: String?
    /// Shows the exercise's photo.
    var exerciseID: String?
    let tokens: Tokens

    var body: some View {
        HStack(spacing: Space.s3) {
            if let exerciseID { ExerciseThumb(exerciseID: exerciseID, tokens: tokens) }
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(tokens.body).lineLimit(1)
                if let detail { Text(detail).font(tokens.caption).foregroundStyle(.secondary) }
            }
        }
        .padding(Space.s3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Next: \(title)")
        .accessibilityValue(detail ?? "")
    }
}

extension View {
    /// The margins and background of a run screen; the display stays on.
    func runPage(_ tk: Tokens) -> some View {
        padding(.horizontal, Space.s4)
            .padding(.bottom, Space.s2)
            .frame(maxWidth: tk.contentWidth)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
            .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }
}
