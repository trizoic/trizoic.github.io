import SwiftUI

struct WavyLineShape: Shape {
    var waves: Int = 4
    var amplitude: CGFloat = 3

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let steps = max(waves * 12, 24)
        for index in 0...steps {
            let t = CGFloat(index) / CGFloat(steps)
            let x = rect.minX + t * rect.width
            let y = rect.midY + sin(t * CGFloat(waves) * 2 * .pi) * amplitude
            if index == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        return path
    }
}
