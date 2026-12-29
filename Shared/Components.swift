import SwiftUI
import PonumikaCore

/// Shared controls. Liquid Glass (iOS 27 SDK) is used only for controls that float
/// over an activity background, never for content: the system adapts it to Reduce
/// Transparency, Increase Contrast and Reduce Motion by itself.

/// The activity gradient, full bleed, with readable white text on top.
struct ActivityBackground: View {
    let entry: CatalogEntry
    let tokens: Tokens

    var body: some View {
        tokens.gradient(for: entry).ignoresSafeArea()
    }
}

/// The one primary button on a screen.
struct PrimaryButton: View {
    let title: String
    var label: String?
    let tokens: Tokens
    var enabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(tokens.bodyStrong)
                .frame(maxWidth: .infinity, minHeight: tokens.ctaHeight)
        }
        .buttonStyle(.glassProminent)
        .tint(tokens.good)
        .foregroundStyle(tokens.onGradient)
        .disabled(!enabled)
        .accessibilityLabel(label ?? title)
    }
}

/// The large green check that ends or advances a run.
struct CheckButton: View {
    let label: String
    let tokens: Tokens
    var fullWidth = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "checkmark")
                .font(tokens.title)
                .frame(minWidth: tokens.ctaHeight * 1.4, maxWidth: fullWidth ? .infinity : nil,
                       minHeight: tokens.ctaHeight)
        }
        .buttonStyle(.glassProminent)
        .tint(tokens.good)
        .foregroundStyle(tokens.onGradient)
        .accessibilityLabel(label)
    }
}

/// A choice among several (length, routine): selected is filled and carries a
/// check, so selection never depends on colour alone.
struct ChoiceChip: View {
    let title: String
    let selected: Bool
    let tokens: Tokens
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Space.s1) {
                if selected { Image(systemName: "checkmark").imageScale(.small) }
                Text(title)
            }
            .font(tokens.bodyStrong)
            .frame(maxWidth: .infinity, minHeight: tokens.compactHeight)
        }
        .buttonStyle(.glass)
        .tint(selected ? tokens.good : nil)
        .foregroundStyle(tokens.onGradient)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// − value + on a gradient. Two real buttons, so VoiceOver, Voice Control and
/// Switch Control can all press them.
struct ValueStepper: View {
    let title: String
    let unit: String
    @Binding var value: Double
    let step: Double
    let tokens: Tokens

    var body: some View {
        HStack(spacing: Space.s2) {
            Text(title).font(tokens.body)
            Spacer()
            stepButton("minus", delta: -step, label: "Less \(title.lowercased())")
            Text(value.formatted())
                .font(tokens.bodyStrong).monospacedDigit()
                .frame(minWidth: tokens.ctaHeight)
                .accessibilityLabel("\(title) \(value.formatted()) \(unit)")
            stepButton("plus", delta: step, label: "More \(title.lowercased())")
        }
        .foregroundStyle(tokens.onGradient)
        .padding(Space.s3)
        .background(.white.opacity(0.15), in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
    }

    private func stepButton(_ symbol: String, delta: Double, label: String) -> some View {
        Button { value = max(0, value + delta) } label: {
            Image(systemName: symbol)
                .frame(minWidth: tokens.tapTarget, minHeight: tokens.tapTarget)
        }
        .buttonStyle(.glass)
        .accessibilityLabel(label)
    }
}

/// A warning line: icon and words, warm colour as a reinforcement only.
struct CautionLine: View {
    let text: String
    let tokens: Tokens
    var onGradient = false

    var body: some View {
        Label(text, systemImage: "exclamationmark.triangle")
            .font(tokens.caption)
            .foregroundStyle(onGradient ? tokens.cautionOnGradient : tokens.caution)
    }
}

/// A quiet text action on a gradient (Close, Back). Large enough to hit.
struct QuietButton: View {
    let title: String
    let tokens: Tokens
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(tokens.caption)
                .frame(minWidth: tokens.tapTarget, minHeight: tokens.tapTarget)
        }
        .buttonStyle(.plain)
        .foregroundStyle(tokens.onGradientSecondary)
    }
}
