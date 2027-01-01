import SwiftUI

struct FilmStripShape: Shape {
    var holeCount: Int = 9

    func path(in rect: CGRect) -> Path {
        var path = Path(roundedRect: rect, cornerRadius: min(8, rect.width * 0.03))
        for hole in sprocketHoles(in: rect) {
            path.addRoundedRect(in: hole, cornerSize: CGSize(width: 1.6, height: 1.6))
        }
        return path
    }

    func sprocketHoles(in rect: CGRect) -> [CGRect] {
        let holeWidth = rect.width * 0.075
        let holeHeight = rect.height * 0.038
        let sideMargin = rect.width * 0.038
        let verticalInset = rect.height * 0.06
        let usable = rect.height - verticalInset * 2
        let count = max(holeCount, 4)

        var holes: [CGRect] = []
        for index in 0..<count {
            let y = rect.minY + verticalInset + (CGFloat(index) + 0.5) * (usable / CGFloat(count)) - holeHeight / 2
            holes.append(CGRect(x: rect.minX + sideMargin, y: y, width: holeWidth, height: holeHeight))
            holes.append(CGRect(x: rect.maxX - sideMargin - holeWidth, y: y, width: holeWidth, height: holeHeight))
        }
        return holes
    }
}
