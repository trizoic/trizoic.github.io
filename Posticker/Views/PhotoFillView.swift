import SwiftUI
import UIKit

struct PhotoFillView: View {
    let image: UIImage
    let scale: CGFloat
    let offset: CGSize

    var body: some View {
        GeometryReader { proxy in
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: proxy.size.width, height: proxy.size.height)
                .scaleEffect(scale)
                .offset(offset)
        }
        .clipped()
    }
}
