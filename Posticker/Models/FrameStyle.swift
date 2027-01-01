import SwiftUI

enum FrameStyle: String, CaseIterable, Identifiable, Hashable {
    case postageStamp
    case ticketStub
    case polaroid
    case scallopedBadge
    case arch
    case filmStrip
    case wavySticker

    var id: String { rawValue }

    var title: String {
        switch self {
        case .postageStamp: return "经典邮票"
        case .ticketStub: return "复古票根"
        case .polaroid: return "拍立得"
        case .scallopedBadge: return "花边贴纸"
        case .arch: return "复古拱门"
        case .filmStrip: return "胶片边框"
        case .wavySticker: return "波浪贴纸"
        }
    }

    var symbolName: String {
        switch self {
        case .postageStamp: return "seal"
        case .ticketStub: return "ticket"
        case .polaroid: return "camera"
        case .scallopedBadge: return "star.circle"
        case .arch: return "building.columns"
        case .filmStrip: return "film"
        case .wavySticker: return "seal.fill"
        }
    }

    /// Width divided by height.
    var aspectRatio: CGFloat {
        switch self {
        case .postageStamp: return 0.78
        case .ticketStub: return 0.70
        case .polaroid: return 0.80
        case .scallopedBadge: return 1.0
        case .arch: return 0.72
        case .filmStrip: return 0.66
        case .wavySticker: return 1.0
        }
    }

    var usesPaperColor: Bool {
        switch self {
        case .filmStrip: return false
        default: return true
        }
    }

    var showsStampDetails: Bool {
        self == .postageStamp
    }
}

enum PerforationStyle: String, CaseIterable, Identifiable, Hashable {
    case classic
    case bold
    case fine

    var id: String { rawValue }

    var title: String {
        switch self {
        case .classic: return "经典齿孔"
        case .bold: return "大圆齿孔"
        case .fine: return "细密齿孔"
        }
    }

    func holeRadius(for rect: CGRect) -> CGFloat {
        let shortSide = min(rect.width, rect.height)
        switch self {
        case .classic: return max(3.5, shortSide * 0.018)
        case .bold: return max(5.0, shortSide * 0.028)
        case .fine: return max(2.6, shortSide * 0.012)
        }
    }

    func holeCount(length: CGFloat, radius: CGFloat) -> Int {
        let spacing = radius * 2.55
        return max(6, Int((length / spacing).rounded()))
    }
}
