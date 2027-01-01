import SwiftUI

struct ScallopedBadgeShape: Shape {
    var scallops: Int = 18

    func path(in rect: CGRect) -> Path {
        modulatedCirclePath(
            in: rect,
            lobes: scallops,
            inset: 0.06,
            amplitude: 0.07,
            samplesPerLobe: 10
        )
    }
}

struct WavyStickerShape: Shape {
    var waves: Int = 12

    func path(in rect: CGRect) -> Path {
        modulatedCirclePath(
            in: rect,
            lobes: waves,
            inset: 0.08,
            amplitude: 0.055,
            samplesPerLobe: 14,
            sine: true
        )
    }
}

private func modulatedCirclePath(
    in rect: CGRect,
    lobes: Int,
    inset: CGFloat,
    amplitude: CGFloat,
    samplesPerLobe: Int,
    sine: Bool = false
) -> Path {
    var path = Path()
    let center = CGPoint(x: rect.midX, y: rect.midY)
    let base = min(rect.width, rect.height) / 2 * (1 - inset)
    let amp = min(rect.width, rect.height) / 2 * amplitude
    let steps = max(lobes * samplesPerLobe, 24)

    for index in 0...steps {
        let t = CGFloat(index) / CGFloat(steps)
        let angle = t * 2 * .pi - .pi / 2
        let wave: CGFloat
        if sine {
            wave = sin(t * CGFloat(lobes) * 2 * .pi)
        } else {
            wave = (cos(t * CGFloat(lobes) * 2 * .pi) + 1) / 2 * 2 - 1
        }
        let radius = base + amp * wave
        let point = CGPoint(
            x: center.x + cos(angle) * radius,
            y: center.y + sin(angle) * radius
        )
        if index == 0 {
            path.move(to: point)
        } else {
            path.addLine(to: point)
        }
    }
    path.closeSubpath()
    return path
}
