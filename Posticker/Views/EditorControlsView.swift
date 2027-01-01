import SwiftUI

enum EditorTool: String, CaseIterable, Identifiable {
    case frames
    case filters
    case paper
    case background
    case text

    var id: String { rawValue }

    var title: String {
        switch self {
        case .frames: return "相框"
        case .filters: return "滤镜"
        case .paper: return "纸张"
        case .background: return "背景"
        case .text: return "文字"
        }
    }

    var symbolName: String {
        switch self {
        case .frames: return "rectangle.on.rectangle.angled"
        case .filters: return "camera.filters"
        case .paper: return "doc.plaintext"
        case .background: return "circle.lefthalf.filled"
        case .text: return "textformat"
        }
    }
}

struct EditorControlsView: View {
    @Bindable var model: EditorModel
    @Binding var selectedTool: EditorTool
    var namespace: Namespace.ID
    var onExportSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            toolSwitcher
            toolPanel
            saveRow
        }
        .padding(16)
        .containerShape(.rect(cornerRadius: PostickerGlass.trayCornerRadius))
        .postickerGlassTray()
        .sensoryFeedback(.selection, trigger: selectedTool)
        .sensoryFeedback(.selection, trigger: model.frameStyle)
        .sensoryFeedback(.selection, trigger: model.filter)
        .sensoryFeedback(.selection, trigger: model.paperColor)
        .sensoryFeedback(.selection, trigger: model.canvasBackground)
    }

    private var toolSwitcher: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            PostickerGlassContainer(spacing: 10) {
                HStack(spacing: 8) {
                    ForEach(EditorTool.allCases) { tool in
                        Button {
                            withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                                selectedTool = tool
                            }
                        } label: {
                            Label(tool.title, systemImage: tool.symbolName)
                                .font(.footnote.weight(.semibold))
                                .labelStyle(.titleAndIcon)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)
                        .postickerSelectedGlass(isSelected: selectedTool == tool)
                        .postickerGlassEffectID("tool-\(tool.rawValue)", in: namespace)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var toolPanel: some View {
        switch selectedTool {
        case .frames:
            framePicker
        case .filters:
            filterPicker
        case .paper:
            paperPanel
        case .background:
            colorRow(CanvasBackground.allCases, selected: model.canvasBackground) { color in
                withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                    model.canvasBackground = color
                }
            } swatch: { $0.color } title: { $0.title }
        case .text:
            textPanel
        }
    }

    private var framePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            PostickerGlassContainer(spacing: 10) {
                HStack(spacing: 8) {
                    ForEach(FrameStyle.allCases) { style in
                        Button {
                            withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                                model.frameStyle = style
                            }
                        } label: {
                            Label(style.title, systemImage: style.symbolName)
                                .font(.footnote.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)
                        .postickerSelectedGlass(isSelected: model.frameStyle == style)
                        .postickerGlassEffectID("frame-\(style.rawValue)", in: namespace)
                    }
                }
            }
        }
    }

    private var filterPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            PostickerGlassContainer(spacing: 10) {
                HStack(spacing: 8) {
                    ForEach(PhotoFilter.allCases) { filter in
                        Button {
                            withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                                model.filter = filter
                                model.refreshFilteredImage()
                            }
                        } label: {
                            Text(filter.title)
                                .font(.footnote.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)
                        .postickerSelectedGlass(isSelected: model.filter == filter)
                        .postickerGlassEffectID("filter-\(filter.rawValue)", in: namespace)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var paperPanel: some View {
        if model.frameStyle.usesPaperColor {
            colorRow(PaperColor.allCases, selected: model.paperColor) { color in
                withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                    model.paperColor = color
                }
            } swatch: { $0.color } title: { $0.title }
        } else {
            Text("胶片边框使用固定片基颜色。")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var textPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            if model.frameStyle.showsStampDetails {
                Toggle("显示邮戳", isOn: $model.showPostmark)
                Toggle("显示内边框", isOn: $model.showInnerBorder)

                Button {
                    model.showPostmark.toggle()
                } label: {
                    Label(model.showPostmark ? "隐藏邮戳" : "显示邮戳", systemImage: "seal")
                }
                .postickerGlassButton()

                Picker("齿孔样式", selection: $model.perforationStyle) {
                    ForEach(PerforationStyle.allCases) { style in
                        Text(style.title).tag(style)
                    }
                }
                .pickerStyle(.segmented)

                HStack(spacing: 8) {
                    TextField("面值", text: $model.denomination)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 72)
                    TextField("题字", text: $model.caption)
                        .textFieldStyle(.roundedBorder)
                    TextField("日期", text: $model.dateText)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 110)
                }
            } else {
                TextField("写一句短短的话", text: $model.caption)
                    .textFieldStyle(.roundedBorder)
            }
        }
    }

    private var saveRow: some View {
        HStack(spacing: 10) {
            Button {
                withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                    model.resetTransform()
                }
            } label: {
                Label("复位", systemImage: "arrow.counterclockwise")
            }
            .postickerGlassButton()

            Spacer(minLength: 8)

            Button(action: onExportSave) {
                Label("保存到相册", systemImage: "square.and.arrow.down")
                    .fontWeight(.semibold)
            }
            .postickerGlassButton(prominent: true)
            .disabled(model.isBusy)
        }
    }

    private func colorRow<Item: Identifiable>(
        _ items: [Item],
        selected: Item,
        action: @escaping (Item) -> Void,
        swatch: @escaping (Item) -> Color,
        title: @escaping (Item) -> String
    ) -> some View where Item: Equatable {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(items) { item in
                    Button {
                        action(item)
                    } label: {
                        VStack(spacing: 6) {
                            Circle()
                                .fill(swatch(item))
                                .frame(width: 30, height: 30)
                                .overlay {
                                    Circle()
                                        .stroke(
                                            item == selected ? Color.accentColor : Color.primary.opacity(0.12),
                                            lineWidth: item == selected ? 2.5 : 1
                                        )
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
