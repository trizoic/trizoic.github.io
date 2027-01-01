import CoreTransferable
import PhotosUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var model = EditorModel()
    @State private var pickerItem: PhotosPickerItem?
    @State private var shareFile: PNGShareFile?
    @State private var dragStart: CGSize = .zero
    @State private var scaleStart: CGFloat = 1
    @State private var isDragging = false
    @State private var isScaling = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                canvas
                ScrollView {
                    EditorControlsView(model: model)
                }
                .frame(maxHeight: 320)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("贴纸邮局")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
            .overlay(alignment: .top) { banner }
            .onChange(of: pickerItem) { _, newItem in
                guard let newItem else { return }
                Task { await loadPhoto(newItem) }
            }
            .onChange(of: exportFingerprint) { _, _ in
                refreshShareFile()
            }
            .onAppear {
                refreshShareFile()
            }
        }
    }

    private var canvas: some View {
        FrameCanvasView(
            image: model.displayImage,
            style: model.frameStyle,
            paperColor: model.paperColor,
            canvasBackground: model.canvasBackground,
            caption: model.caption,
            dateText: model.dateText,
            denomination: model.denomination,
            showPostmark: model.showPostmark,
            showInnerBorder: model.showInnerBorder,
            perforationStyle: model.perforationStyle,
            photoScale: model.photoScale,
            photoOffset: model.photoOffset
        )
        .contentShape(Rectangle())
        .gesture(canvasGestures)
        .onTapGesture(count: 2) {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                model.resetTransform()
            }
        }
        .overlay(alignment: .bottom) {
            Text("拖动或双指缩放照片，双击复位")
                .font(.caption2)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(.bottom, 10)
        }
    }

    private var canvasGestures: some Gesture {
        SimultaneousGesture(
            DragGesture()
                .onChanged { value in
                    if !isDragging {
                        dragStart = model.photoOffset
                        isDragging = true
                    }
                    model.photoOffset = CGSize(
                        width: dragStart.width + value.translation.width,
                        height: dragStart.height + value.translation.height
                    )
                }
                .onEnded { _ in
                    isDragging = false
                    refreshShareFile()
                },
            MagnificationGesture()
                .onChanged { value in
                    if !isScaling {
                        scaleStart = model.photoScale
                        isScaling = true
                    }
                    model.photoScale = model.clampScale(scaleStart * value)
                }
                .onEnded { _ in
                    isScaling = false
                    refreshShareFile()
                }
        )
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            PhotosPicker(selection: $pickerItem, matching: .images) {
                Label("导入", systemImage: "photo.on.rectangle")
            }
        }
        ToolbarItemGroup(placement: .topBarTrailing) {
            Button {
                Task { await saveToPhotos() }
            } label: {
                Label("保存", systemImage: "square.and.arrow.down")
            }
            .disabled(model.isBusy)

            if let shareFile {
                ShareLink(
                    item: shareFile,
                    preview: SharePreview("贴纸邮局", image: Image(uiImage: shareFile.previewImage))
                ) {
                    Label("分享", systemImage: "square.and.arrow.up")
                }
            } else {
                Label("分享", systemImage: "square.and.arrow.up")
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var banner: some View {
        if let message = model.bannerMessage {
            Text(message)
                .font(.footnote.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(.top, 8)
                .transition(.move(edge: .top).combined(with: .opacity))
        }
    }

    private var exportFingerprint: String {
        [
            model.frameStyle.rawValue,
            model.paperColor.rawValue,
            model.canvasBackground.rawValue,
            model.filter.rawValue,
            model.caption,
            model.dateText,
            model.denomination,
            String(model.showPostmark),
            String(model.showInnerBorder),
            model.perforationStyle.rawValue,
            String(model.displayImage.hash)
        ].joined(separator: "|")
    }

    @MainActor
    private func refreshShareFile() {
        guard let image = PhotoExportService.render(model: model),
              let data = image.pngData() else {
            shareFile = nil
            return
        }
        shareFile = PNGShareFile(data: data, previewImage: image)
    }

    @MainActor
    private func loadPhoto(_ item: PhotosPickerItem) async {
        model.isBusy = true
        defer { model.isBusy = false }
        do {
            if let data = try await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                model.replacePhoto(image)
                showBanner("已导入照片")
            } else {
                showBanner("无法读取这张照片")
            }
        } catch {
            showBanner("导入失败，请重试")
        }
    }

    @MainActor
    private func saveToPhotos() async {
        model.isBusy = true
        defer { model.isBusy = false }
        guard let image = PhotoExportService.render(model: model) else {
            showBanner("导出失败")
            return
        }
        do {
            try await PhotoLibrarySaver.save(image)
            if let data = image.pngData() {
                shareFile = PNGShareFile(data: data, previewImage: image)
            }
            showBanner("已保存到相册")
        } catch {
            showBanner(error.localizedDescription)
        }
    }

    @MainActor
    private func showBanner(_ message: String) {
        withAnimation {
            model.bannerMessage = message
        }
        Task {
            try? await Task.sleep(for: .seconds(2.2))
            await MainActor.run {
                if model.bannerMessage == message {
                    withAnimation {
                        model.bannerMessage = nil
                    }
                }
            }
        }
    }
}

struct PNGShareFile: Transferable {
    let data: Data
    let previewImage: UIImage

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { file in
            file.data
        }
    }
}

#Preview {
    ContentView()
}
