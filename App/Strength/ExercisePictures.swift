import PonumikaCore
import PonumikaExercisePhotos
import PonumikaExercises
import SwiftUI

/// The start and end photos of an exercise, taking turns. With Reduce Motion both
/// positions stand side by side.
struct ExercisePhotoView: View {
    let exerciseID: String
    let name: String
    let tokens: Tokens
    @State private var pictures: [UIImage] = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if pictures.count == 2, reduceMotion {
                HStack(spacing: 0) { picture(0); picture(1) }
            } else if pictures.count == 2 {
                TimelineView(.periodic(from: .now, by: 0.8)) { ctx in
                    let end = Int(ctx.date.timeIntervalSinceReferenceDate / 0.8) % 2 == 1
                    ZStack {
                        picture(0)
                        picture(1).opacity(end ? 1 : 0)
                    }
                }
            } else {
                Color.secondary.opacity(0.15)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Start and end positions: \(name)")
        .accessibilityAddTraits(.isImage)
        .task(id: exerciseID) {
            guard let photo = ExercisePhoto.photo(forExerciseID: exerciseID) else { pictures = []; return }
            pictures = await [photo.start, photo.end].asyncImages()
        }
    }

    private func picture(_ i: Int) -> some View {
        Color.clear
            .overlay { Image(uiImage: pictures[i]).resizable().scaledToFill() }
            .clipped()
    }
}

private extension [URL] {
    /// Decoded off the main thread.
    func asyncImages() async -> [UIImage] {
        var out: [UIImage] = []
        for url in self {
            if let raw = UIImage(contentsOfFile: url.path), let ready = await raw.byPreparingForDisplay() { out.append(ready) }
        }
        return out
    }
}

/// The small start photo in lists.
struct ExerciseThumb: View {
    let exerciseID: String
    let tokens: Tokens
    @State private var picture: UIImage?

    var body: some View {
        Color.secondary.opacity(0.15)
            .overlay { if let picture { Image(uiImage: picture).resizable().scaledToFill() } }
            .frame(width: tokens.tapTarget, height: tokens.tapTarget)
            .clipShape(RoundedRectangle(cornerRadius: tokens.controlRadius / 2, style: .continuous))
            .accessibilityHidden(true)
            .task(id: exerciseID) {
                let side = tokens.tapTarget * 3
                guard let url = ExercisePhoto.photo(forExerciseID: exerciseID)?.start,
                      let raw = UIImage(contentsOfFile: url.path) else { picture = nil; return }
                picture = await raw.byPreparingThumbnail(ofSize: CGSize(width: side * 1.5, height: side))
            }
    }
}

/// An exercise in a list: photo, name, muscles.
struct ExerciseRow: View {
    let exercise: ExerciseSummary
    let tokens: Tokens

    var body: some View {
        HStack(spacing: Space.s3) {
            ExerciseThumb(exerciseID: exercise.id, tokens: tokens)
            VStack(alignment: .leading, spacing: 0) {
                Text(exercise.name).font(tokens.body).foregroundStyle(.primary)
                Text(MuscleMap.list(exercise.primaryMuscles)).font(tokens.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Front and back of the body with the muscles worked in colour.
/// Drawing: "Muscles front and back" by Patrick J. Lynch, CC BY-SA 4.0, changed.
struct MuscleMapView: View {
    let map: MuscleMap
    var labels = false
    let tokens: Tokens

    var body: some View {
        HStack(spacing: Space.s2) {
            ForEach(MuscleMap.Side.allCases, id: \.self) { panel($0) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(map.spoken)
        .accessibilityAddTraits(.isImage)
    }

    private func panel(_ side: MuscleMap.Side) -> some View {
        ZStack {
            Image("MuscleBody-\(side.rawValue)").resizable().scaledToFit().opacity(0.6)
            ForEach(map.layers(side)) { layer in
                Image("MuscleMask-\(side.rawValue)-\(layer.muscle)").renderingMode(.template).resizable().scaledToFit()
                    .foregroundStyle(layer.role == .primary ? tokens.musclePrimary : tokens.muscleSecondary)
            }
        }
        .padding(Space.s1)
        .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
        .overlay(alignment: .topLeading) {
            if labels {
                Text(side == .front ? "Front" : "Back").font(tokens.caption).foregroundStyle(.secondary).padding(Space.s2)
            }
        }
    }
}

/// Which colour is which, in words.
struct MuscleLegend: View {
    let map: MuscleMap
    let tokens: Tokens

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s1) {
            row(tokens.musclePrimary, "Primary: \(MuscleMap.list(map.primary))")
            row(tokens.muscleSecondary, "Secondary: \(MuscleMap.list(map.secondary))")
        }
        .accessibilityHidden(true)
    }

    private func row(_ color: Color, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.s2) {
            Image(systemName: "square.fill").foregroundStyle(color)
            Text(text).foregroundStyle(.secondary)
        }
        .font(tokens.caption)
    }
}

extension ExerciseSummary {
    var muscleMap: MuscleMap { MuscleMap(primary: primaryMuscles, secondary: secondaryMuscles) }
}

/// A number with − and +, which can also be typed.
struct NumberBox: View {
    let title: String
    let spoken: String
    @Binding var value: Double
    let step: Double
    let field: SetField
    var focus: FocusState<SetField?>.Binding
    let tokens: Tokens
    @State private var text = ""

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s1) {
            Text(title).font(tokens.caption).foregroundStyle(.secondary).accessibilityHidden(true)
            HStack(spacing: Space.s1) {
                button("minus", -step, "Less \(spoken)")
                TextField(title, text: $text)
                    .font(tokens.title).monospacedDigit().multilineTextAlignment(.center)
                    .keyboardType(field == .weight ? .decimalPad : .numberPad)
                    .focused(focus, equals: field)
                    .frame(maxWidth: .infinity, minHeight: tokens.ctaHeight)
                    .overlay(RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous)
                        .stroke(Color.secondary.opacity(0.4), lineWidth: 1))
                    .accessibilityLabel(spoken)
                button("plus", step, "More \(spoken)")
            }
        }
        .onAppear { show() }
        .onChange(of: value) { if focus.wrappedValue != field { show() } }
        .onChange(of: text) {
            guard focus.wrappedValue == field else { return }
            value = max(0, Double(text.replacingOccurrences(of: ",", with: ".")) ?? 0)
        }
        .onChange(of: focus.wrappedValue) { old, new in
            if new == field, value == 0 { text = "" }
            if old == field, new != field { show() }
        }
    }

    private func show() { text = value.formatted(.number.grouping(.never)) }

    private func button(_ symbol: String, _ delta: Double, _ label: String) -> some View {
        Button {
            value = max(0, value + delta)
            show()
        } label: {
            Image(systemName: symbol).font(tokens.body)
                .frame(minWidth: tokens.tapTarget, minHeight: tokens.ctaHeight)
                .overlay(RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous)
                    .stroke(Color.secondary.opacity(0.4), lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
