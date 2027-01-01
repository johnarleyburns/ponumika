import SwiftUI
import PonumikaCore
import ImageIO

/// The prototype's stick figures, exactly. `design/figures-src/render_figures.py`
/// renders the prototype's own figure code (`prototype/src/buddy.js`: poses,
/// props, scenes, timing) frame by frame in a browser; the app plays those
/// frames. Nothing here redraws a figure. One set for phone and one smaller set
/// for the Watch (bundle folders `phone` and `watch`).
struct SpriteManifest: Decodable, Sendable {
    struct Run: Decodable, Sendable {
        let loopMs: Int
        let frames: [String]
    }
    let tile: [String: String]
    let run: [String: Run]
}

@MainActor
final class FigureSprites {
    static let shared = FigureSprites()

    #if os(watchOS)
    private let folder = "watch"
    #else
    private let folder = "phone"
    #endif
    private let manifest: SpriteManifest?
    private var cache: [String: CGImage] = [:]
    private var recent: [String] = []
    private let cacheLimit = 24

    private init() {
        let url = Bundle.main.url(forResource: "figures", withExtension: "json", subdirectory: folder)
        manifest = url.flatMap { try? Data(contentsOf: $0) }.flatMap { try? JSONDecoder().decode(SpriteManifest.self, from: $0) }
    }

    /// Light-ink still for a tile (no face), as on the prototype's Today tiles.
    func tile(_ id: String) -> CGImage? {
        manifest?.tile[id].flatMap(image)
    }

    /// The scene frame for `id` after `seconds` of the activity, looping.
    func frame(_ id: String, seconds: Double) -> CGImage? {
        guard let run = manifest?.run[id], !run.frames.isEmpty else { return nil }
        let loop = Double(run.loopMs) / 1000
        let phase = seconds.truncatingRemainder(dividingBy: loop) / loop
        let index = min(run.frames.count - 1, max(0, Int(phase * Double(run.frames.count))))
        return image(run.frames[index])
    }

    private func image(_ file: String) -> CGImage? {
        if let hit = cache[file] { return hit }
        let name = (file as NSString).deletingPathExtension
        guard let url = Bundle.main.url(forResource: name, withExtension: "png", subdirectory: folder),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
        cache[file] = image
        recent.append(file)
        if recent.count > cacheLimit, !recent.isEmpty {
            // Keep tiles (few, small) and trim the oldest animation frames.
            let drop = recent.removeFirst()
            if drop.hasPrefix("run-") { cache[drop] = nil } else { recent.append(drop) }
        }
        return image
    }
}

/// A prototype scene: `tile` is the light-ink still for gradients, otherwise the
/// animated scene (dark ink with a face; it needs the activity's colour behind it, see `SceneFigure`).
struct ActivityFigure: View {
    let id: String
    var seconds: Double?

    var body: some View {
        Group {
            if let cg = seconds.map({ FigureSprites.shared.frame(id, seconds: $0) }) ?? FigureSprites.shared.tile(id) {
                Image(decorative: cg, scale: 2)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
            } else {
                Color.clear
            }
        }
        .accessibilityHidden(true)
    }
}

/// The moving figure on its activity's colour, as on the prototype's run screen.
struct SceneFigure: View {
    let entry: CatalogEntry
    let seconds: Double
    let tokens: Tokens

    var body: some View {
        ActivityFigure(id: entry.figureID, seconds: seconds)
            .padding(.horizontal, Space.s1)
            .background(tokens.scene(for: entry),
                        in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
    }
}

/// A card with the figure, a name and one line under it (Today, summary, options, About).
struct FigureCard<Actions: View>: View {
    let entry: CatalogEntry
    let title: String
    var line: String?
    var figureWidth: CGFloat = 230
    /// Room above the figure for buttons.
    var headroom: CGFloat = Space.s2
    let tokens: Tokens
    @ViewBuilder let actions: Actions

    var body: some View {
        VStack(spacing: Space.s1) {
            ActivityFigure(id: entry.figureID)
                .frame(maxWidth: figureWidth)
                .padding(.top, headroom)
            Text(title).font(tokens.title).foregroundStyle(tokens.onGradient)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            if let line {
                Text(line).font(tokens.body).foregroundStyle(tokens.onGradientSecondary)
                    .multilineTextAlignment(.center)
            }
            actions
        }
        .padding(Space.s4)
        .frame(maxWidth: .infinity)
        .background(tokens.hero(for: entry),
                    in: RoundedRectangle(cornerRadius: tokens.cardRadius, style: .continuous))
    }
}

extension FigureCard where Actions == EmptyView {
    init(entry: CatalogEntry, title: String, line: String? = nil, figureWidth: CGFloat = 230, tokens: Tokens) {
        self.init(entry: entry, title: title, line: line, figureWidth: figureWidth, headroom: Space.s2, tokens: tokens) { EmptyView() }
    }
}

/// The small square picture of an activity in a list.
struct ActivityThumb: View {
    let entry: CatalogEntry
    let tokens: Tokens
    var size: CGFloat = 48

    var body: some View {
        ActivityFigure(id: entry.figureID)
            .frame(width: size, height: size)
            .background(tokens.scene(for: entry),
                        in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
            .accessibilityHidden(true)
    }
}
