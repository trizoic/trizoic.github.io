import XCTest
@testable import Posticker

final class FrameStyleTests: XCTestCase {
    func testAllFrameStylesArePresent() {
        let titles = FrameStyle.allCases.map(\.title)
        XCTAssertEqual(FrameStyle.allCases.count, 7)
        XCTAssertTrue(titles.contains("经典邮票"))
        XCTAssertTrue(titles.contains("复古票根"))
        XCTAssertTrue(titles.contains("拍立得"))
        XCTAssertTrue(titles.contains("花边贴纸"))
        XCTAssertTrue(titles.contains("复古拱门"))
        XCTAssertTrue(titles.contains("胶片边框"))
        XCTAssertTrue(titles.contains("波浪贴纸"))
    }

    func testVintageFiltersArePresent() {
        let titles = PhotoFilter.allCases.map(\.title)
        XCTAssertEqual(PhotoFilter.allCases.count, 6)
        XCTAssertEqual(titles.first, "原图")
        XCTAssertTrue(titles.contains("暖调胶片"))
        XCTAssertTrue(titles.contains("复古褪色"))
        XCTAssertTrue(titles.contains("黑白纪实"))
        XCTAssertTrue(titles.contains("拍立得暖色"))
        XCTAssertTrue(titles.contains("轻柔颗粒"))
    }

    func testPaperAndCanvasPresets() {
        XCTAssertGreaterThanOrEqual(PaperColor.allCases.count, 4)
        XCTAssertGreaterThanOrEqual(CanvasBackground.allCases.count, 4)
        XCTAssertEqual(PerforationStyle.allCases.count, 3)
    }
}
