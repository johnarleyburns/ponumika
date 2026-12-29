import Testing
@testable import PonumikaCore

@Suite struct FigureGeometryTests {
    private func close(_ a: Double, _ b: Double, _ eps: Double = 0.001) -> Bool { abs(a - b) < eps }

    @Test func straightFigureStandsOnTheGround() {
        let p = FigurePose(aL: 0, aR: 0, lL: 0, lR: 0)
        let s = FigureGeometry.segments(for: p)
        #expect(close(s.hip.y, 80) && close(s.shoulder.y, 50))
        #expect(close(s.leftLeg[2].y, 120) && close(s.rightLeg[2].y, 120))
        #expect(close(s.leftArm[2].y, 50 + 31))
    }

    @Test func limbLengthsAreConstant() {
        for p in [FigurePose.standing, .curl, .stride, .cheer] {
            let s = FigureGeometry.segments(for: p)
            #expect(close(s.leftArm[0].distance(to: s.leftArm[1]), 16))
            #expect(close(s.leftArm[1].distance(to: s.leftArm[2]), 15))
            #expect(close(s.rightLeg[0].distance(to: s.rightLeg[1]), 20))
            #expect(close(s.rightLeg[1].distance(to: s.rightLeg[2]), 20))
            #expect(close(s.hip.distance(to: s.shoulder), 30))
        }
    }

    @Test func positiveAngleSwingsTheLimbTowardTheLeftEdge() {
        let s = FigureGeometry.segments(for: FigurePose(aL: 90, aR: 0, lL: 0, lR: 0))
        #expect(s.leftArm[1].x < s.shoulder.x)
        #expect(close(s.leftArm[1].y, s.shoulder.y, 0.001))
    }

    @Test func swappingExchangesTheLimbs() {
        let p = FigurePose(aL: 22, fL: -8, aR: -26, fR: -20, lL: -24, sL: 3, lR: 20, sR: 22)
        let a = FigureGeometry.segments(for: p)
        let b = FigureGeometry.segments(for: p.swapped)
        #expect(a.leftLeg == b.rightLeg && a.rightLeg == b.leftLeg)
        #expect(a.leftArm == b.rightArm && a.rightArm == b.leftArm)
        #expect(p.swapped.swapped == p)
    }

    @Test func headSitsAboveTheShoulder() {
        let s = FigureGeometry.segments(for: .standing)
        #expect(s.headCenter.y < s.shoulder.y)
        #expect(s.headCenter.y - s.headRadius > 0)
    }

    @Test func everyFigureStyleHasAPose() {
        for style in [FigureStyle.standing, .curl, .stride, .cheer] {
            _ = FigurePose.pose(for: style)
        }
        #expect(FigurePose.pose(for: .cheer).aL > 90)
    }

    @Test func allCatalogPosesStayInsideTheBox() {
        for e in ActivityCatalog.all {
            let s = FigureGeometry.segments(for: .pose(for: e.figure))
            let pts = s.leftArm + s.rightArm + s.leftLeg + s.rightLeg + [s.headCenter]
            for p in pts {
                #expect(p.x >= 0 && p.x <= FigureGeometry.width, "\(e.id) x \(p.x)")
                #expect(p.y >= 0 && p.y <= FigureGeometry.height, "\(e.id) y \(p.y)")
            }
        }
    }
}
