import Foundation

enum PhotoFilter: String, CaseIterable, Identifiable, Hashable {
    case original
    case warmFilm
    case fadedVintage
    case noirDocumentary
    case polaroidWarm
    case softGrainVignette

    var id: String { rawValue }

    var title: String {
        switch self {
        case .original: return "原图"
        case .warmFilm: return "暖调胶片"
        case .fadedVintage: return "复古褪色"
        case .noirDocumentary: return "黑白纪实"
        case .polaroidWarm: return "拍立得暖色"
        case .softGrainVignette: return "轻柔颗粒"
        }
    }
}
