import SwiftUI
import UIKit

enum PhotoExportService {
    @MainActor
    static func render(model: EditorModel) -> UIImage? {
        let canvas = FrameCanvasView(
            image: model.displayImage,
            style: model.frameStyle,
            paperColor: model.paperColor,
            canvasBackground: model.canvasBackground,
            caption: model.caption,
            dateText: model.dateText,
            denomination: model.denomination,
            showPostmark: model.showPostmark,
            showInnerBorder: model.showInnerBorder,
            perforationStyle: model.perforationStyle,
            photoScale: model.photoScale,
            photoOffset: model.photoOffset,
            showsShadow: false
        )
        .frame(width: EditorModel.exportCanvasSize.width, height: EditorModel.exportCanvasSize.height)

        let renderer = ImageRenderer(content: canvas)
        renderer.scale = 3
        renderer.isOpaque = true
        return renderer.uiImage
    }

    static func writeTemporaryPNG(_ image: UIImage) -> URL? {
        guard let data = image.pngData() else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Posticker.png")
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }
}
