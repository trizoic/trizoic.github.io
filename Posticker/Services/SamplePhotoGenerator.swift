import UIKit

enum SamplePhotoGenerator {
    static func makeSample(size: CGSize = CGSize(width: 1200, height: 1600)) -> UIImage {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { context in
            let cg = context.cgContext
            let rect = CGRect(origin: .zero, size: size)

            let sky = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [
                    UIColor(red: 0.98, green: 0.78, blue: 0.52, alpha: 1).cgColor,
                    UIColor(red: 0.93, green: 0.55, blue: 0.42, alpha: 1).cgColor,
                    UIColor(red: 0.45, green: 0.58, blue: 0.72, alpha: 1).cgColor
                ] as CFArray,
                locations: [0, 0.42, 1]
            )
            if let sky {
                cg.drawLinearGradient(
                    sky,
                    start: CGPoint(x: 0, y: 0),
                    end: CGPoint(x: 0, y: size.height),
                    options: []
                )
            }

            cg.setFillColor(UIColor(red: 1, green: 0.93, blue: 0.72, alpha: 0.95).cgColor)
            cg.fillEllipse(in: CGRect(x: size.width * 0.62, y: size.height * 0.12, width: 180, height: 180))

            drawHill(
                in: cg,
                rect: rect,
                baseline: size.height * 0.62,
                amplitude: 90,
                color: UIColor(red: 0.36, green: 0.50, blue: 0.42, alpha: 1)
            )
            drawHill(
                in: cg,
                rect: rect,
                baseline: size.height * 0.74,
                amplitude: 70,
                color: UIColor(red: 0.27, green: 0.40, blue: 0.34, alpha: 1)
            )

            cg.setFillColor(UIColor(red: 0.22, green: 0.32, blue: 0.28, alpha: 1).cgColor)
            cg.fill(CGRect(x: 0, y: size.height * 0.84, width: size.width, height: size.height * 0.16))

            cg.setFillColor(UIColor(white: 1, alpha: 0.18).cgColor)
            for index in 0..<18 {
                let x = CGFloat((index * 97) % Int(size.width))
                let y = CGFloat((index * 53) % Int(size.height * 0.45))
                cg.fillEllipse(in: CGRect(x: x, y: y, width: 46, height: 18))
            }
        }
    }

    private static func drawHill(
        in cg: CGContext,
        rect: CGRect,
        baseline: CGFloat,
        amplitude: CGFloat,
        color: UIColor
    ) {
        cg.setFillColor(color.cgColor)
        cg.beginPath()
        cg.move(to: CGPoint(x: 0, y: rect.height))
        cg.addLine(to: CGPoint(x: 0, y: baseline))
        let steps = 24
        for index in 0...steps {
            let t = CGFloat(index) / CGFloat(steps)
            let x = t * rect.width
            let y = baseline + sin(t * .pi * 2.2) * amplitude
            cg.addLine(to: CGPoint(x: x, y: y))
        }
        cg.addLine(to: CGPoint(x: rect.width, y: rect.height))
        cg.closePath()
        cg.fillPath()
    }
}
