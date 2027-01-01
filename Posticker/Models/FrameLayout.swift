import SwiftUI

enum FrameLayout {
    static func fittedFrame(in canvas: CGSize, style: FrameStyle, padding: CGFloat = 22) -> CGRect {
        let maxWidth = max(1, canvas.width - padding * 2)
        let maxHeight = max(1, canvas.height - padding * 2)
        var width = maxWidth
        var height = width / style.aspectRatio
        if height > maxHeight {
            height = maxHeight
            width = height * style.aspectRatio
        }
        return CGRect(
            x: (canvas.width - width) / 2,
            y: (canvas.height - height) / 2,
            width: width,
            height: height
        )
    }

    static func photoWindow(in frame: CGRect, style: FrameStyle) -> CGRect {
        switch style {
        case .postageStamp:
            return frame.insetBy(dx: frame.width * 0.10, dy: frame.height * 0.10)
        case .ticketStub:
            return frame.insetBy(dx: frame.width * 0.10, dy: frame.height * 0.08)
        case .polaroid:
            let side = frame.width * 0.08
            return CGRect(
                x: frame.minX + side,
                y: frame.minY + side,
                width: frame.width - side * 2,
                height: frame.height * 0.72
            )
        case .scallopedBadge:
            return frame.insetBy(dx: frame.width * 0.12, dy: frame.height * 0.12)
        case .arch:
            return CGRect(
                x: frame.minX + frame.width * 0.10,
                y: frame.minY + frame.height * 0.08,
                width: frame.width * 0.80,
                height: frame.height * 0.84
            )
        case .filmStrip:
            return CGRect(
                x: frame.minX + frame.width * 0.16,
                y: frame.minY + frame.height * 0.08,
                width: frame.width * 0.68,
                height: frame.height * 0.84
            )
        case .wavySticker:
            return frame.insetBy(dx: frame.width * 0.10, dy: frame.height * 0.10)
        }
    }
}
