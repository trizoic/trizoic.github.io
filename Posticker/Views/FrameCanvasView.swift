import SwiftUI
import UIKit

struct FrameCanvasView: View {
    let image: UIImage
    let style: FrameStyle
    let paperColor: PaperColor
    let canvasBackground: CanvasBackground
    let caption: String
    let dateText: String
    let denomination: String
    let showPostmark: Bool
    let showInnerBorder: Bool
    let perforationStyle: PerforationStyle
    let photoScale: CGFloat
    let photoOffset: CGSize
    var showsShadow: Bool = true
    var fillsCanvas: Bool = true

    var body: some View {
        GeometryReader { proxy in
            let canvas = proxy.size
            let frame = FrameLayout.fittedFrame(in: canvas, style: style, padding: fillsCanvas ? 22 : 28)
            ZStack {
                if fillsCanvas {
                    canvasBackground.color
                }
                framedPhoto(size: frame.size)
                    .shadow(
                        color: showsShadow ? Color.black.opacity(0.18) : .clear,
                        radius: showsShadow ? 16 : 0,
                        y: showsShadow ? 8 : 0
                    )
                    .position(x: frame.midX, y: frame.midY)
            }
        }
    }

    @ViewBuilder
    private func framedPhoto(size: CGSize) -> some View {
        let frame = CGRect(origin: .zero, size: size)
        switch style {
        case .postageStamp:
            postageStamp(in: frame)
        case .ticketStub:
            ticketStub(in: frame)
        case .polaroid:
            polaroid(in: frame)
        case .scallopedBadge:
            scallopedBadge(in: frame)
        case .arch:
            archFrame(in: frame)
        case .filmStrip:
            filmStrip(in: frame)
        case .wavySticker:
            wavySticker(in: frame)
        }
    }

    private func postageStamp(in frame: CGRect) -> some View {
        let window = FrameLayout.photoWindow(in: frame, style: .postageStamp)
        return ZStack {
            PostageStampShape(style: perforationStyle)
                .fill(paperColor.color)
            PhotoFillView(image: image, scale: photoScale, offset: photoOffset)
                .frame(width: window.width, height: window.height)
                .position(x: window.midX, y: window.midY)
            if showInnerBorder {
                Rectangle()
                    .stroke(paperColor.ink.opacity(0.35), lineWidth: 1.2)
                    .frame(width: window.width, height: window.height)
                    .position(x: window.midX, y: window.midY)
            }
            stampChrome(frame: frame, window: window)
        }
        .frame(width: frame.width, height: frame.height)
        .clipShape(PostageStampShape(style: perforationStyle))
    }

    private func stampChrome(frame: CGRect, window: CGRect) -> some View {
        ZStack {
            Text(denomination)
                .font(.system(size: max(11, frame.width * 0.055), weight: .bold, design: .serif))
                .foregroundStyle(paperColor.ink.opacity(0.85))
                .position(x: frame.width * 0.16, y: frame.height * 0.075)

            VStack(spacing: 2) {
                Text(caption)
                    .font(.system(size: max(10, frame.width * 0.042), weight: .medium, design: .serif))
                Text(dateText)
                    .font(.system(size: max(8, frame.width * 0.032), weight: .regular, design: .serif))
            }
            .foregroundStyle(paperColor.ink.opacity(0.88))
            .position(x: frame.midX, y: frame.height * 0.945)

            if showPostmark {
                PostmarkOverlay(dateText: dateText)
                    .frame(width: frame.width * 0.34, height: frame.width * 0.34)
                    .position(x: window.maxX - frame.width * 0.08, y: window.minY + frame.height * 0.10)
            }
        }
        .frame(width: frame.width, height: frame.height)
        .allowsHitTesting(false)
    }

    private func ticketStub(in frame: CGRect) -> some View {
        let window = FrameLayout.photoWindow(in: frame, style: .ticketStub)
        return ZStack {
            TicketStubShape()
                .fill(paperColor.color)
            PhotoFillView(image: image, scale: photoScale, offset: photoOffset)
                .frame(width: window.width, height: window.height)
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                .position(x: window.midX, y: window.midY)
            TicketTearLine()
                .stroke(paperColor.ink.opacity(0.45), style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
            Text(caption.isEmpty ? "ADMIT ONE" : caption)
                .font(.system(size: max(10, frame.width * 0.045), weight: .semibold, design: .serif))
                .foregroundStyle(paperColor.ink.opacity(0.8))
                .position(x: frame.midX, y: frame.height * 0.955)
        }
        .frame(width: frame.width, height: frame.height)
        .clipShape(TicketStubShape())
    }

    private func polaroid(in frame: CGRect) -> some View {
        let window = FrameLayout.photoWindow(in: frame, style: .polaroid)
        let cardColor = paperColor == .kraft ? PaperColor.vintageCream.color : paperColor.color
        return ZStack {
            PolaroidShape()
                .fill(cardColor)
            PhotoFillView(image: image, scale: photoScale, offset: photoOffset)
                .frame(width: window.width, height: window.height)
                .position(x: window.midX, y: window.midY)
            Text(caption)
                .font(.system(size: max(13, frame.width * 0.055), weight: .medium, design: .serif))
                .foregroundStyle(Color(red: 0.25, green: 0.22, blue: 0.20))
                .position(x: frame.midX, y: frame.height * 0.90)
        }
        .frame(width: frame.width, height: frame.height)
    }

    private func scallopedBadge(in frame: CGRect) -> some View {
        ZStack {
            ScallopedBadgeShape()
                .fill(paperColor.color)
            PhotoFillView(image: image, scale: photoScale, offset: photoOffset)
                .clipShape(ScallopedBadgeShape())
                .padding(frame.width * 0.08)
            ScallopedBadgeShape()
                .stroke(Color.white.opacity(0.9), lineWidth: 5)
                .padding(frame.width * 0.03)
        }
        .frame(width: frame.width, height: frame.height)
    }

    private func archFrame(in frame: CGRect) -> some View {
        let window = FrameLayout.photoWindow(in: frame, style: .arch)
        return ZStack {
            ArchFrameShape()
                .fill(paperColor.color)
            PhotoFillView(image: image, scale: photoScale, offset: photoOffset)
                .frame(width: window.width, height: window.height)
                .clipShape(ArchPhotoShape())
                .position(x: window.midX, y: window.midY)
            ArchFrameShape()
                .stroke(paperColor.ink.opacity(0.18), lineWidth: 1.4)
            if showInnerBorder {
                ArchPhotoShape()
                    .stroke(paperColor.ink.opacity(0.28), lineWidth: 1)
                    .frame(width: window.width, height: window.height)
                    .position(x: window.midX, y: window.midY)
            }
        }
        .frame(width: frame.width, height: frame.height)
        .clipShape(ArchFrameShape())
    }

    private func filmStrip(in frame: CGRect) -> some View {
        let window = FrameLayout.photoWindow(in: frame, style: .filmStrip)
        return ZStack {
            FilmStripShape()
                .fill(Color(red: 0.08, green: 0.08, blue: 0.08), style: FillStyle(eoFill: true))
            PhotoFillView(image: image, scale: photoScale, offset: photoOffset)
                .frame(width: window.width, height: window.height)
                .position(x: window.midX, y: window.midY)
            filmMarkings(in: frame)
        }
        .frame(width: frame.width, height: frame.height)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    private func filmMarkings(in frame: CGRect) -> some View {
        ZStack {
            Text("POSTICKER 400")
                .font(.system(size: max(7, frame.width * 0.028), weight: .bold, design: .monospaced))
                .foregroundStyle(Color(red: 0.92, green: 0.72, blue: 0.28).opacity(0.9))
                .rotationEffect(.degrees(-90))
                .position(x: frame.width * 0.145, y: frame.midY)

            Text("24A")
                .font(.system(size: max(8, frame.width * 0.032), weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.72))
                .position(x: frame.width * 0.855, y: frame.height * 0.12)

            Text("▶ 24")
                .font(.system(size: max(7, frame.width * 0.028), weight: .medium, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.55))
                .position(x: frame.width * 0.855, y: frame.height * 0.90)
        }
        .frame(width: frame.width, height: frame.height)
        .allowsHitTesting(false)
    }

    private func wavySticker(in frame: CGRect) -> some View {
        ZStack {
            WavyStickerShape()
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.22), radius: 8, y: 4)
            PhotoFillView(image: image, scale: photoScale, offset: photoOffset)
                .clipShape(WavyStickerShape())
                .padding(frame.width * 0.045)
            WavyStickerShape()
                .stroke(Color.white, lineWidth: 8)
        }
        .frame(width: frame.width, height: frame.height)
    }
}
