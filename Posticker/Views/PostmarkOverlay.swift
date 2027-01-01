import SwiftUI

struct PostmarkOverlay: View {
    var dateText: String

    var body: some View {
        ZStack {
            Circle()
                .stroke(style: StrokeStyle(lineWidth: 2.2, dash: [3.5, 2.4]))
            Circle()
                .stroke(lineWidth: 1.1)
                .padding(7)
            VStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { _ in
                    WavyLineShape(waves: 3, amplitude: 2.2)
                        .stroke(lineWidth: 1.15)
                        .frame(height: 7)
                }
            }
            .padding(.horizontal, 12)
            .offset(y: -6)
            Text(dateText)
                .font(.system(size: 9, weight: .semibold, design: .serif))
                .offset(y: 16)
        }
        .foregroundStyle(Color(red: 0.55, green: 0.16, blue: 0.14).opacity(0.80))
        .rotationEffect(.degrees(-18))
        .allowsHitTesting(false)
    }
}
