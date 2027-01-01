import CoreImage
import CoreImage.CIFilterBuiltins
import UIKit

enum FilterService {
    private static let context = CIContext(options: [.cacheIntermediates: false])

    static func apply(_ filter: PhotoFilter, to image: UIImage) -> UIImage {
        guard filter != .original else { return image }
        guard let cgImage = image.cgImage else { return image }

        var output = CIImage(cgImage: cgImage)
        let extent = output.extent

        switch filter {
        case .original:
            break
        case .warmFilm:
            output = photoEffect("CIPhotoEffectTransfer", image: output)
            output = temperature(output, target: 4800, tint: 8)
            output = colorControls(output, saturation: 1.08, brightness: 0.02, contrast: 1.05)
        case .fadedVintage:
            output = photoEffect("CIPhotoEffectFade", image: output)
            output = colorControls(output, saturation: 0.78, brightness: 0.05, contrast: 0.90)
        case .noirDocumentary:
            output = photoEffect("CIPhotoEffectNoir", image: output)
        case .polaroidWarm:
            output = photoEffect("CIPhotoEffectInstant", image: output)
            output = temperature(output, target: 5000, tint: 12)
        case .softGrainVignette:
            output = vignette(output, intensity: 0.85, radius: 1.7)
            output = grain(over: output, extent: extent)
        }

        output = output.cropped(to: extent)
        guard let rendered = context.createCGImage(output, from: extent) else { return image }
        return UIImage(cgImage: rendered, scale: image.scale, orientation: .up)
    }

    private static func photoEffect(_ name: String, image: CIImage) -> CIImage {
        guard let filter = CIFilter(name: name) else { return image }
        filter.setValue(image, forKey: kCIInputImageKey)
        return filter.outputImage ?? image
    }

    private static func temperature(_ image: CIImage, target: CGFloat, tint: CGFloat) -> CIImage {
        let filter = CIFilter.temperatureAndTint()
        filter.inputImage = image
        filter.neutral = CIVector(x: 6500, y: 0)
        filter.targetNeutral = CIVector(x: target, y: tint)
        return filter.outputImage ?? image
    }

    private static func colorControls(
        _ image: CIImage,
        saturation: Float,
        brightness: Float,
        contrast: Float
    ) -> CIImage {
        let filter = CIFilter.colorControls()
        filter.inputImage = image
        filter.saturation = saturation
        filter.brightness = brightness
        filter.contrast = contrast
        return filter.outputImage ?? image
    }

    private static func vignette(_ image: CIImage, intensity: Float, radius: Float) -> CIImage {
        let filter = CIFilter.vignette()
        filter.inputImage = image
        filter.intensity = intensity
        filter.radius = radius
        return filter.outputImage ?? image
    }

    private static func grain(over image: CIImage, extent: CGRect) -> CIImage {
        let generator = CIFilter.randomGenerator()
        guard let noise = generator.outputImage?.cropped(to: extent) else { return image }

        let mono = noise.applyingFilter("CIColorMatrix", parameters: [
            "inputRVector": CIVector(x: 0, y: 1, z: 0, w: 0),
            "inputGVector": CIVector(x: 0, y: 1, z: 0, w: 0),
            "inputBVector": CIVector(x: 0, y: 1, z: 0, w: 0),
            "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 0),
            "inputBiasVector": CIVector(x: 0, y: 0, z: 0, w: 1)
        ])
        let faded = mono.applyingFilter("CIColorMatrix", parameters: [
            "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 0.16)
        ])
        return faded.composited(over: image).cropped(to: extent)
    }
}
