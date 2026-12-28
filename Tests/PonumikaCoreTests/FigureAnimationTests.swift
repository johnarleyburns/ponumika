import Testing
@testable import PonumikaCore

@Suite struct FigureAnimationTests {
    @Test func aCycleTakesTwoBeats() {
        #expect(FigureAnimation.period(bpm: 120) == 1.0)
        #expect(FigureAnimation.period(bpm: 60) == 2.0)
        #expect(FigureAnimation.period(bpm: 0) == nil)
        #expect(FigureAnimation.period(bpm: -5) == nil)
    }

    @Test func startsAtPoseAAndReachesPoseBHalfwayThrough() {
        let a = FigureAnimation.pose(style: .stride, bpm: 120, elapsed: 0)
        let b = FigureAnimation.pose(style: .stride, bpm: 120, elapsed: 0.5)
        let back = FigureAnimation.pose(style: .stride, bpm: 120, elapsed: 1.0)
        #expect(a == .stride)
        #expect(abs(b.lL - FigurePose.stride.swapped.lL) < 1e-9)
        #expect(abs(back.lL - FigurePose.stride.lL) < 1e-9)
    }

    @Test func aStillFigureStaysPutWhenThereIsNoBeat() {
        let p = FigureAnimation.pose(style: .curl, bpm: 0, elapsed: 37)
        #expect(p == FigureAnimation.pose(style: .curl, bpm: 0, elapsed: 0))
    }

    @Test func negativeTimeIsTheStartPose() {
        #expect(FigureAnimation.pose(style: .cheer, bpm: 124, elapsed: -3) == .cheer)
    }

    @Test func blendEndpointsAndMidpoint() {
        let a = FigurePose.standing
        let b = FigurePose.curl
        #expect(a.blended(to: b, amount: 0) == a)
        #expect(a.blended(to: b, amount: 1) == b)
        let mid = a.blended(to: b, amount: 0.5)
        #expect(abs(mid.fL - (a.fL + b.fL) / 2) < 1e-9)
    }

    @Test func everyStyleKeepsTheLimbsInsideTheFigureBox() {
        for style in [FigureStyle.standing, .curl, .stride, .cheer] {
            for step in 0...20 {
                let pose = FigureAnimation.pose(style: style, bpm: 128, elapsed: Double(step) * 0.0586)
                let s = FigureGeometry.segments(for: pose)
                let pts = [s.hip, s.shoulder] + [s.leftArm, s.rightArm, s.leftLeg, s.rightLeg].flatMap { $0 }
                for p in pts {
                    #expect(p.x >= 0 && p.x <= FigureGeometry.width, "\(style) x \(p.x)")
                    #expect(p.y >= -4 && p.y <= FigureGeometry.height, "\(style) y \(p.y)")
                }
            }
        }
    }
}
