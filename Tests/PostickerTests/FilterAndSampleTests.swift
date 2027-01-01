import UIKit
import XCTest
@testable import Posticker

final class FilterAndSampleTests: XCTestCase {
    func testSamplePhotoHasExpectedSize() {
        let image = SamplePhotoGenerator.makeSample(size: CGSize(width: 600, height: 800))
        XCTAssertEqual(image.size.width, 600, accuracy: 0.5)
        XCTAssertEqual(image.size.height, 800, accuracy: 0.5)
        XCTAssertNotNil(image.cgImage)
    }

    func testOriginalFilterReturnsSameImage() {
        let sample = SamplePhotoGenerator.makeSample(size: CGSize(width: 120, height: 160))
        let output = FilterService.apply(.original, to: sample)
        XCTAssertEqual(output.size.width, sample.size.width, accuracy: 0.5)
        XCTAssertEqual(output.size.height, sample.size.height, accuracy: 0.5)
    }

    func testEachVintageFilterProducesImage() {
        let sample = SamplePhotoGenerator.makeSample(size: CGSize(width: 160, height: 200))
        for filter in PhotoFilter.allCases {
            let output = FilterService.apply(filter, to: sample)
            XCTAssertNotNil(output.cgImage, "filter \(filter) produced no image")
            XCTAssertEqual(output.size.width, sample.size.width, accuracy: 1)
            XCTAssertEqual(output.size.height, sample.size.height, accuracy: 1)
        }
    }

    func testEditorModelStartsWithSamplePhoto() {
        let model = EditorModel()
        XCTAssertEqual(model.frameStyle, .postageStamp)
        XCTAssertEqual(model.filter, .original)
        XCTAssertNotNil(model.displayImage.cgImage)
        XCTAssertEqual(model.photoScale, 1)
    }
}
