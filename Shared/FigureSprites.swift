import SwiftUI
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
/// animated scene (dark ink, for the cream scene card).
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
