import SwiftUI

struct TicketStubShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let corner = min(12, min(rect.width, rect.height) * 0.04)
        let notch = min(16, rect.height * 0.055)
        let midY = rect.midY

        path.move(to: CGPoint(x: rect.minX + corner, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - corner, y: rect.minY))
        path.addArc(
            center: CGPoint(x: rect.maxX - corner, y: rect.minY + corner),
            radius: corner,
            startAngle: .degrees(-90),
            endAngle: .degrees(0),
            clockwise: false
        )

        path.addLine(to: CGPoint(x: rect.maxX, y: midY - notch))
        path.addArc(
            center: CGPoint(x: rect.maxX, y: midY),
            radius: notch,
            startAngle: .degrees(-90),
            endAngle: .degrees(90),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - corner))
        path.addArc(
            center: CGPoint(x: rect.maxX - corner, y: rect.maxY - corner),
            radius: corner,
            startAngle: .degrees(0),
            endAngle: .degrees(90),
            clockwise: false
        )

        path.addLine(to: CGPoint(x: rect.minX + corner, y: rect.maxY))
        path.addArc(
            center: CGPoint(x: rect.minX + corner, y: rect.maxY - corner),
            radius: corner,
            startAngle: .degrees(90),
            endAngle: .degrees(180),
            clockwise: false
        )

        path.addLine(to: CGPoint(x: rect.minX, y: midY + notch))
        path.addArc(
            center: CGPoint(x: rect.minX, y: midY),
            radius: notch,
            startAngle: .degrees(90),
            endAngle: .degrees(-90),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + corner))
        path.addArc(
            center: CGPoint(x: rect.minX + corner, y: rect.minY + corner),
            radius: corner,
            startAngle: .degrees(180),
            endAngle: .degrees(270),
            clockwise: false
        )
        path.closeSubpath()
        return path
    }
}

struct TicketTearLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let y = rect.midY
        path.move(to: CGPoint(x: rect.minX + 18, y: y))
        path.addLine(to: CGPoint(x: rect.maxX - 18, y: y))
        return path
    }
}
