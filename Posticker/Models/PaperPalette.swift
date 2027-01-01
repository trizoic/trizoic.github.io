import SwiftUI

enum PaperColor: String, CaseIterable, Identifiable, Hashable {
    case pureWhite
    case vintageCream
    case kraft
    case blush
    case mint
    case sky
    case lavender

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pureWhite: return "纯白"
        case .vintageCream: return "复古奶油"
        case .kraft: return "牛皮纸"
        case .blush: return "浅粉"
        case .mint: return "薄荷"
        case .sky: return "晴空"
        case .lavender: return "薰衣草"
        }
    }

    var color: Color {
        switch self {
        case .pureWhite: return Color(red: 0.99, green: 0.99, blue: 0.98)
        case .vintageCream: return Color(red: 0.96, green: 0.91, blue: 0.80)
        case .kraft: return Color(red: 0.76, green: 0.62, blue: 0.44)
        case .blush: return Color(red: 0.96, green: 0.84, blue: 0.84)
        case .mint: return Color(red: 0.80, green: 0.90, blue: 0.84)
        case .sky: return Color(red: 0.80, green: 0.88, blue: 0.95)
        case .lavender: return Color(red: 0.86, green: 0.82, blue: 0.93)
        }
    }

    var ink: Color {
        switch self {
        case .kraft: return Color(red: 0.28, green: 0.18, blue: 0.10)
        default: return Color(red: 0.28, green: 0.22, blue: 0.18)
        }
    }
}

enum CanvasBackground: String, CaseIterable, Identifiable, Hashable {
    case warmGray
    case ivory
    case charcoal
    case dustyRose
    case sage
    case midnight

    var id: String { rawValue }

    var title: String {
        switch self {
        case .warmGray: return "暖灰"
        case .ivory: return "象牙"
        case .charcoal: return "炭黑"
        case .dustyRose: return "灰粉"
        case .sage: return "鼠尾草"
        case .midnight: return "午夜蓝"
        }
    }

    var color: Color {
        switch self {
        case .warmGray: return Color(red: 0.90, green: 0.87, blue: 0.82)
        case .ivory: return Color(red: 0.97, green: 0.95, blue: 0.90)
        case .charcoal: return Color(red: 0.16, green: 0.16, blue: 0.17)
        case .dustyRose: return Color(red: 0.86, green: 0.74, blue: 0.74)
        case .sage: return Color(red: 0.72, green: 0.78, blue: 0.70)
        case .midnight: return Color(red: 0.12, green: 0.16, blue: 0.24)
        }
    }
}
