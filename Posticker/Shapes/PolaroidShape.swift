import SwiftUI

struct PolaroidShape: Shape {
    func path(in rect: CGRect) -> Path {
        Path(roundedRect: rect, cornerRadius: min(6, rect.width * 0.02))
    }
}
