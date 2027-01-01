import SwiftUI

struct EditorControlsView: View {
    @Bindable var model: EditorModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("相框样式")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(FrameStyle.allCases) { style in
                        chip(
                            title: style.title,
                            systemImage: style.symbolName,
                            selected: model.frameStyle == style
                        ) {
                            model.frameStyle = style
                        }
                    }
                }
                .padding(.horizontal, 2)
            }

            sectionTitle("复古滤镜")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(PhotoFilter.allCases) { filter in
                        chip(title: filter.title, selected: model.filter == filter) {
                            model.filter = filter
                            model.refreshFilteredImage()
                        }
                    }
                }
                .padding(.horizontal, 2)
            }

            if model.frameStyle.usesPaperColor {
                sectionTitle("纸张颜色")
                colorRow(PaperColor.allCases, selected: model.paperColor) { color in
                    model.paperColor = color
                } swatch: { $0.color } title: { $0.title }
            }

            sectionTitle("画布背景")
            colorRow(CanvasBackground.allCases, selected: model.canvasBackground) { color in
                model.canvasBackground = color
            } swatch: { $0.color } title: { $0.title }

            if model.frameStyle.showsStampDetails {
                stampDetails
            } else {
                captionField
            }
        }
        .padding(16)
        .background(.ultraThinMaterial)
    }

    private var stampDetails: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("邮票细节")
            Toggle("显示邮戳", isOn: $model.showPostmark)
            Toggle("显示内边框", isOn: $model.showInnerBorder)

            Picker("齿孔样式", selection: $model.perforationStyle) {
                ForEach(PerforationStyle.allCases) { style in
                    Text(style.title).tag(style)
                }
            }
            .pickerStyle(.segmented)

            HStack {
                TextField("面值", text: $model.denomination)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 72)
                TextField("题字", text: $model.caption)
                    .textFieldStyle(.roundedBorder)
                TextField("日期", text: $model.dateText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 110)
            }
        }
    }

    private var captionField: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("题字")
            TextField("写一句短短的话", text: $model.caption)
                .textFieldStyle(.roundedBorder)
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
    }

    private func chip(
        title: String,
        systemImage: String? = nil,
        selected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
            }
            .font(.footnote.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(selected ? Color.accentColor : Color.primary.opacity(0.06), in: Capsule())
            .foregroundStyle(selected ? Color.white : Color.primary)
        }
        .buttonStyle(.plain)
    }

    private func colorRow<Item: Identifiable>(
        _ items: [Item],
        selected: Item,
        action: @escaping (Item) -> Void,
        swatch: @escaping (Item) -> Color,
        title: @escaping (Item) -> String
    ) -> some View where Item: Equatable {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(items) { item in
                    Button {
                        action(item)
                    } label: {
                        VStack(spacing: 4) {
                            Circle()
                                .fill(swatch(item))
                                .frame(width: 28, height: 28)
                                .overlay {
                                    Circle()
                                        .stroke(item == selected ? Color.accentColor : Color.primary.opacity(0.12), lineWidth: item == selected ? 2.5 : 1)
                                }
                            Text(title(item))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
