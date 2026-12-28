import Foundation

/// Joint angles of the stick figure, in degrees, in the prototype's convention
/// (prototype/src/buddy.js): an angle rotates a limb that hangs straight down,
/// positive turns it toward the left edge of the screen. Arm angles are
/// relative to the torso; leg angles are absolute. `a` is the upper arm, `f` the
/// forearm relative to it, `l` the thigh, `s` the shin relative to it.
public struct FigurePose: Sendable, Equatable {
    public var aL, fL, aR, fR: Double
    public var lL, sL, lR, sR: Double
    /// Torso lean about the hip.
    public var ub: Double

    public init(aL: Double = 10, fL: Double = 0, aR: Double = -10, fR: Double = 0,
                lL: Double = 6, sL: Double = 0, lR: Double = -6, sR: Double = 0, ub: Double = 0) {
        self.aL = aL; self.fL = fL; self.aR = aR; self.fR = fR
        self.lL = lL; self.sL = sL; self.lR = lR; self.sR = sR
        self.ub = ub
    }

    public static let standing = FigurePose()
    /// Both forearms curled up, as in the prototype's strength figure.
    public static let curl = FigurePose(aL: 6, fL: -75, aR: -6, fR: -75)
    /// A walking stride (prototype `walk`, first keyframe).
    public static let stride = FigurePose(aL: 22, fL: -8, aR: -26, fR: -20,
                                          lL: -24, sL: 3, lR: 20, sR: 22, ub: 2)
    /// Arms up and out, a small step: dance and yoga on Today tiles.
    public static let cheer = FigurePose(aL: 150, fL: -10, aR: -150, fR: 10,
                                         lL: 12, sL: 0, lR: -12, sR: 0)

    public static func pose(for style: FigureStyle) -> FigurePose {
        switch style {
        case .standing: return .standing
        case .curl: return .curl
        case .stride: return .stride
        case .cheer: return .cheer
        }
    }

    /// Left and right limbs exchanged: the other half of a walking or dancing
    /// cycle (the prototype's `mir`). The torso lean is unchanged.
    public var swapped: FigurePose {
        FigurePose(aL: aR, fL: fR, aR: aL, fR: fL, lL: lR, sL: sR, lR: lL, sR: sL, ub: ub)
    }
}

public struct FigurePoint: Sendable, Equatable {
    public var x: Double
    public var y: Double
    public init(_ x: Double, _ y: Double) { self.x = x; self.y = y }

    func distance(to other: FigurePoint) -> Double {
        ((x - other.x) * (x - other.x) + (y - other.y) * (y - other.y)).squareRoot()
    }
}

/// Joint positions in a 160 x 128 box, hip at (80, 80), ground at y = 120.
public struct FigureSegments: Sendable, Equatable {
    public var hip: FigurePoint
    public var shoulder: FigurePoint
    public var headCenter: FigurePoint
    public var headRadius: Double
    public var leftArm: [FigurePoint]   // shoulder, elbow, hand
    public var rightArm: [FigurePoint]
    public var leftLeg: [FigurePoint]   // hip, knee, foot
    public var rightLeg: [FigurePoint]
}

public enum FigureGeometry {
    public static let width = 160.0
    public static let height = 128.0
    public static let torsoLength = 30.0
    public static let upperArm = 16.0, foreArm = 15.0
    public static let thigh = 20.0, shin = 20.0
    public static let headRadius = 10.0
    public static let neck = 4.0

    /// Unit vector of a limb hanging straight down and rotated by `degrees`.
    static func direction(_ degrees: Double) -> (dx: Double, dy: Double) {
        let r = degrees * .pi / 180
        return (-sin(r), cos(r))
    }

    static func chain(from start: FigurePoint, _ l1: Double, _ a1: Double,
                      _ l2: Double, _ a2: Double) -> [FigurePoint] {
        let d1 = direction(a1), d2 = direction(a2)
        let mid = FigurePoint(start.x + l1 * d1.dx, start.y + l1 * d1.dy)
        return [start, mid, FigurePoint(mid.x + l2 * d2.dx, mid.y + l2 * d2.dy)]
    }

    public static func segments(for pose: FigurePose) -> FigureSegments {
        let hip = FigurePoint(80, 80)
        let lean = pose.ub * .pi / 180
        let shoulder = FigurePoint(hip.x + torsoLength * sin(lean), hip.y - torsoLength * cos(lean))
        let up = headRadius + neck
        let head = FigurePoint(shoulder.x + up * sin(lean), shoulder.y - up * cos(lean))
        return FigureSegments(
            hip: hip, shoulder: shoulder, headCenter: head, headRadius: headRadius,
            leftArm: chain(from: shoulder, upperArm, pose.ub + pose.aL, foreArm, pose.ub + pose.aL + pose.fL),
            rightArm: chain(from: shoulder, upperArm, pose.ub + pose.aR, foreArm, pose.ub + pose.aR + pose.fR),
            leftLeg: chain(from: hip, thigh, pose.lL, shin, pose.lL + pose.sL),
            rightLeg: chain(from: hip, thigh, pose.lR, shin, pose.lR + pose.sR))
    }
}
