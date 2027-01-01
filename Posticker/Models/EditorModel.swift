import Observation
import SwiftUI
import UIKit

@Observable
final class EditorModel {
    var sourceImage: UIImage
    var displayImage: UIImage
    var frameStyle: FrameStyle = .postageStamp
    var paperColor: PaperColor = .vintageCream
    var canvasBackground: CanvasBackground = .warmGray
    var filter: PhotoFilter = .original
    var caption: String = "春日来信"
    var dateText: String = EditorModel.todayStamp()
    var denomination: String = "80"
    var showPostmark: Bool = true
    var showInnerBorder: Bool = true
    var perforationStyle: PerforationStyle = .classic
    var photoScale: CGFloat = 1
    var photoOffset: CGSize = .zero
    var isBusy: Bool = false
    var bannerMessage: String?

    static let minScale: CGFloat = 1
    static let maxScale: CGFloat = 4
    static let exportCanvasSize = CGSize(width: 360, height: 480)

    init(sampleImage: UIImage = SamplePhotoGenerator.makeSample()) {
        let normalized = sampleImage.normalizedOrientation()
        sourceImage = normalized
        displayImage = normalized
    }

    func replacePhoto(_ image: UIImage) {
        sourceImage = image.normalizedOrientation()
        refreshFilteredImage()
        resetTransform()
    }

    func refreshFilteredImage() {
        displayImage = FilterService.apply(filter, to: sourceImage)
    }

    func resetTransform() {
        photoScale = 1
        photoOffset = .zero
    }

    func clampScale(_ value: CGFloat) -> CGFloat {
        min(Self.maxScale, max(Self.minScale, value))
    }

    static func todayStamp() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter.string(from: Date())
    }
}

extension UIImage {
    func normalizedOrientation() -> UIImage {
        guard imageOrientation != .up else { return self }
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = scale
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
