import SwiftUI

/// Compatibility helpers that adopt iOS 26 Liquid Glass when the app is built
/// with the Xcode 26 SDK, and fall back to materials / bordered buttons on
/// Xcode 16 and iOS 17–18.
enum PostickerGlass {
    static let trayCornerRadius: CGFloat = 28
    static let containerSpacing: CGFloat = 14
}

struct PostickerGlassContainer<Content: View>: View {
    var spacing: CGFloat = PostickerGlass.containerSpacing
    @ViewBuilder var content: () -> Content

    var body: some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) {
                content()
            }
        } else {
            content()
        }
        #else
        content()
        #endif
    }
}

extension View {
    @ViewBuilder
    func postickerGlassCapsule(interactive: Bool = false) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            if interactive {
                glassEffect(.regular.interactive(), in: Capsule())
            } else {
                glassEffect(.regular, in: Capsule())
            }
        } else {
            background(.ultraThinMaterial, in: Capsule())
        }
        #else
        background(.ultraThinMaterial, in: Capsule())
        #endif
    }

    @ViewBuilder
    func postickerGlassRounded(cornerRadius: CGFloat = PostickerGlass.trayCornerRadius, interactive: Bool = false) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            if interactive {
                glassEffect(
                    .regular.interactive(),
                    in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                )
            } else {
                glassEffect(
                    .regular,
                    in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                )
            }
        } else {
            background(
                .ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
        }
        #else
        background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        )
        #endif
    }

    @ViewBuilder
    func postickerGlassTray() -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            glassEffect(.regular, in: ConcentricRectangle())
        } else {
            background(
                .ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: PostickerGlass.trayCornerRadius, style: .continuous)
            )
        }
        #else
        background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: PostickerGlass.trayCornerRadius, style: .continuous)
        )
        #endif
    }

    @ViewBuilder
    func postickerGlassEffectID(_ id: String, in namespace: Namespace.ID) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            glassEffectID(id, in: namespace)
        } else {
            self
        }
        #else
        self
        #endif
    }

    @ViewBuilder
    func postickerGlassButton(prominent: Bool = false) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            if prominent {
                buttonStyle(.glassProminent)
            } else {
                buttonStyle(.glass)
            }
        } else if prominent {
            buttonStyle(.borderedProminent)
        } else {
            buttonStyle(.bordered)
        }
        #else
        if prominent {
            buttonStyle(.borderedProminent)
        } else {
            buttonStyle(.bordered)
        }
        #endif
    }

    @ViewBuilder
    func postickerSelectedGlass(isSelected: Bool) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            if isSelected {
                glassEffect(.regular.tint(.accentColor).interactive(), in: Capsule())
            } else {
                glassEffect(.regular.interactive(), in: Capsule())
            }
        } else {
            background(
                isSelected ? Color.accentColor : Color.primary.opacity(0.06),
                in: Capsule()
            )
            .foregroundStyle(isSelected ? Color.white : Color.primary)
        }
        #else
        background(
            isSelected ? Color.accentColor : Color.primary.opacity(0.06),
            in: Capsule()
        )
        .foregroundStyle(isSelected ? Color.white : Color.primary)
        #endif
    }
}
