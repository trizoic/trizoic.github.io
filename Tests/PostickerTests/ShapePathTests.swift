import SwiftUI
import XCTest
@testable import Posticker

final class ShapePathTests: XCTestCase {
    private let rect = CGRect(x: 0, y: 0, width: 300, height: 400)

    func testPostageStampPathIsUsable() {
        for style in PerforationStyle.allCases {
            let path = PostageStampShape(style: style).path(in: rect)
            XCTAssertFalse(path.isEmpty, "stamp path empty for \(style)")
            XCTAssertGreaterThan(path.boundingRect.width, 0)
            XCTAssertGreaterThan(path.boundingRect.height, 0)
        }
    }

    func testDecorativeShapesProduceNonEmptyPaths() {
        let paths: [Path] = [
            TicketStubShape().path(in: rect),
            PolaroidShape().path(in: rect),
            ScallopedBadgeShape().path(in: CGRect(x: 0, y: 0, width: 320, height: 320)),
            ArchFrameShape().path(in: rect),
            ArchPhotoShape().path(in: rect.insetBy(dx: 20, dy: 20)),
            FilmStripShape().path(in: rect),
            WavyStickerShape().path(in: CGRect(x: 0, y: 0, width: 320, height: 320)),
            WavyLineShape().path(in: CGRect(x: 0, y: 0, width: 80, height: 12))
        ]

        for path in paths {
            XCTAssertFalse(path.isEmpty)
            XCTAssertGreaterThan(path.boundingRect.width, 0)
            XCTAssertGreaterThan(path.boundingRect.height, 0)
        }
    }

    func testFilmStripPunchesSprocketHoles() {
        let holes = FilmStripShape().sprocketHoles(in: rect)
        XCTAssertEqual(holes.count, 18)
        XCTAssertTrue(holes.allSatisfy { rect.contains($0) })
    }

    func testFittedFrameStaysInsideCanvas() {
        let canvas = CGSize(width: 360, height: 480)
        for style in FrameStyle.allCases {
            let frame = FrameLayout.fittedFrame(in: canvas, style: style)
            XCTAssertGreaterThan(frame.width, 0)
            XCTAssertGreaterThan(frame.height, 0)
            XCTAssertGreaterThanOrEqual(frame.minX, 0)
            XCTAssertGreaterThanOrEqual(frame.minY, 0)
            XCTAssertLessThanOrEqual(frame.maxX, canvas.width + 0.5)
            XCTAssertLessThanOrEqual(frame.maxY, canvas.height + 0.5)

            let window = FrameLayout.photoWindow(in: frame, style: style)
            XCTAssertGreaterThan(window.width, 0)
            XCTAssertGreaterThan(window.height, 0)
        }
    }
}
