import SwiftUI

struct PostageStampShape: Shape {
    var style: PerforationStyle = .classic

    func path(in rect: CGRect) -> Path {
        let radius = style.holeRadius(for: rect)
        let holesX = style.holeCount(length: rect.width, radius: radius)
        let holesY = style.holeCount(length: rect.height, radius: radius)
        return Self.perforatedPath(in: rect, radius: radius, holesX: holesX, holesY: holesY)
    }

    static func perforatedPath(in rect: CGRect, radius: CGFloat, holesX: Int, holesY: Int) -> Path {
        var path = Path()
        let minX = rect.minX
        let maxX = rect.maxX
        let minY = rect.minY
        let maxY = rect.maxY
        let stepX = rect.width / CGFloat(max(holesX, 1))
        let stepY = rect.height / CGFloat(max(holesY, 1))

        path.move(to: CGPoint(x: minX, y: minY))

        for index in 0..<holesX {
            let cx = minX + (CGFloat(index) + 0.5) * stepX
            path.addLine(to: CGPoint(x: max(minX, cx - radius), y: minY))
            path.addArc(
                center: CGPoint(x: cx, y: minY),
                radius: radius,
                startAngle: .degrees(180),
                endAngle: .degrees(0),
                clockwise: true
            )
        }
        path.addLine(to: CGPoint(x: maxX, y: minY))

        for index in 0..<holesY {
            let cy = minY + (CGFloat(index) + 0.5) * stepY
            path.addLine(to: CGPoint(x: maxX, y: max(minY, cy - radius)))
            path.addArc(
                center: CGPoint(x: maxX, y: cy),
                radius: radius,
                startAngle: .degrees(-90),
                endAngle: .degrees(90),
                clockwise: false
            )
        }
        path.addLine(to: CGPoint(x: maxX, y: maxY))

        for index in 0..<holesX {
            let cx = maxX - (CGFloat(index) + 0.5) * stepX
            path.addLine(to: CGPoint(x: min(maxX, cx + radius), y: maxY))
            path.addArc(
                center: CGPoint(x: cx, y: maxY),
                radius: radius,
                startAngle: .degrees(0),
                endAngle: .degrees(180),
                clockwise: false
            )
        }
        path.addLine(to: CGPoint(x: minX, y: maxY))

        for index in 0..<holesY {
            let cy = maxY - (CGFloat(index) + 0.5) * stepY
            path.addLine(to: CGPoint(x: minX, y: min(maxY, cy + radius)))
            path.addArc(
                center: CGPoint(x: minX, y: cy),
                radius: radius,
                startAngle: .degrees(90),
                endAngle: .degrees(-90),
                clockwise: false
            )
        }
        path.addLine(to: CGPoint(x: minX, y: minY))
        path.closeSubpath()
        return path
    }
}
