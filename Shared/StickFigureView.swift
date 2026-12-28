import SwiftUI
import PonumikaCore

/// The stick figure: round-capped strokes, a smiling face, nothing else.
/// Drawn from `FigureGeometry`, so phone and watch share one figure.
struct StickFigureView: View {
    let pose: FigurePose
    var color: Color = .white

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width / FigureGeometry.width, size.height / FigureGeometry.height)
            let dx = (size.width - FigureGeometry.width * scale) / 2
            let dy = (size.height - FigureGeometry.height * scale) / 2
            func pt(_ p: FigurePoint) -> CGPoint { CGPoint(x: dx + p.x * scale, y: dy + p.y * scale) }

            let s = FigureGeometry.segments(for: pose)
            let style = StrokeStyle(lineWidth: 3.2 * scale, lineCap: .round, lineJoin: .round)

            var limbs = Path()
            limbs.move(to: pt(s.hip))
            limbs.addLine(to: pt(s.shoulder))
            for limb in [s.leftArm, s.rightArm, s.leftLeg, s.rightLeg] {
                limbs.move(to: pt(limb[0]))
                limbs.addLine(to: pt(limb[1]))
                limbs.addLine(to: pt(limb[2]))
            }
            context.stroke(limbs, with: .color(color), style: style)

            let c = pt(s.headCenter)
            let r = s.headRadius * scale
            let head = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
            context.stroke(head, with: .color(color), style: style)

            // Faces are always smiling (owner's rule): two eyes and a smile.
            let eye = 1.3 * scale
            for ex in [-0.38, 0.38] {
                let e = CGRect(x: c.x + ex * r - eye, y: c.y - 0.25 * r - eye, width: 2 * eye, height: 2 * eye)
                context.fill(Path(ellipseIn: e), with: .color(color))
            }
            var smile = Path()
            smile.addArc(center: CGPoint(x: c.x, y: c.y + 0.05 * r), radius: 0.55 * r,
                         startAngle: .degrees(25), endAngle: .degrees(155), clockwise: false)
            context.stroke(smile, with: .color(color),
                           style: StrokeStyle(lineWidth: 1.8 * scale, lineCap: .round))
        }
        .accessibilityHidden(true)
    }
}
