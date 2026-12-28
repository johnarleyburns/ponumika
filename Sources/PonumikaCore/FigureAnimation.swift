import Foundation

/// How the stick figure moves while an activity runs. Pure: the same inputs give
/// the same pose, so phone and watch animate identically and tests can pin it.
public enum FigureAnimation {
    /// Seconds for one full cycle (pose A, pose B, back to A). A step or a rep
    /// per beat, so a cycle is two beats. `bpm <= 0` means the figure holds still.
    public static func period(bpm: Int) -> Double? {
        bpm > 0 ? 120.0 / Double(bpm) : nil
    }

    /// 0 at the start of a cycle, 1 half a cycle later, smooth in between.
    static func phase(elapsed: Double, bpm: Int) -> Double {
        guard let period = period(bpm: bpm), elapsed > 0 else { return 0 }
        let turns = elapsed / period
        return (1 - cos(2 * .pi * turns)) / 2
    }

    /// The two ends of the movement for each style.
    static func ends(for style: FigureStyle) -> (FigurePose, FigurePose) {
        switch style {
        case .standing: return (.standing, FigurePose(aL: 14, fL: 0, aR: -14, fR: 0, lL: 6, sL: 0, lR: -6, sR: 0, ub: 1.5))
        case .curl: return (FigurePose(aL: 6, fL: -4, aR: -6, fR: -4), .curl)
        case .stride: return (.stride, FigurePose.stride.swapped)
        case .cheer: return (.cheer, FigurePose.cheer.swapped)
        }
    }

    public static func pose(style: FigureStyle, bpm: Int, elapsed: Double) -> FigurePose {
        let (a, b) = ends(for: style)
        return a.blended(to: b, amount: phase(elapsed: elapsed, bpm: bpm))
    }
}

public extension FigurePose {
    /// A pose `amount` of the way from `self` to `other` (0 = self, 1 = other).
    func blended(to other: FigurePose, amount t: Double) -> FigurePose {
        func mix(_ x: Double, _ y: Double) -> Double { x + (y - x) * t }
        return FigurePose(aL: mix(aL, other.aL), fL: mix(fL, other.fL), aR: mix(aR, other.aR), fR: mix(fR, other.fR),
                          lL: mix(lL, other.lL), sL: mix(sL, other.sL), lR: mix(lR, other.lR), sR: mix(sR, other.sR),
                          ub: mix(ub, other.ub))
    }
}
