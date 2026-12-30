import SwiftUI

enum UtilityButtonVariant {
    /// Белая поверхность + тонкая обводка и мягкая тень (`bgSurface`)
    case surface
    /// Системный стеклянный оверлей (строго для кнопок поверх фото и карт)
    case frosted
    /// Акцентная кнопка (`palette.primary` + `palette.onPrimary`)
    case accent
}

struct UtilityButton: View {
    @Environment(\.dsPalette) private var palette

    let action: () -> Void
    let title: String
    let icon: String
    let tint: Color?
    let variant: UtilityButtonVariant

    init(
        action: @escaping () -> Void,
        title: String = "",
        icon: String = "",
        tint: Color? = nil,
        variant: UtilityButtonVariant = .surface
    ) {
        self.action = action
        self.title = title
        self.icon = icon
        self.tint = tint
        self.variant = variant
    }

    private var isIconOnly: Bool {
        title.isEmpty && !icon.isEmpty
    }

    private var foregroundColor: Color {
        switch variant {
        case .surface, .frosted:
            return DSColors.textPrimary
        case .accent:
            return palette.onPrimary
        }
    }

    private var labelContent: some View {
        HStack(spacing: DSSpacing.xs) {
            if !icon.isEmpty {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
            }

            if !title.isEmpty {
                Text(title)
                    .dsTextStyle(.callout)
            }
        }
        .foregroundStyle(foregroundColor)
        .padding(.horizontal, isIconOnly ? 0 : DSSpacing.md)
        .frame(
            minWidth: DSSpacing.minTouchTarget,
            minHeight: DSSpacing.minTouchTarget
        )
        .contentShape(Capsule())
    }

    var body: some View {
        switch variant {
        case .surface:
            Button(action: action) {
                labelContent
                    .background(
                        Capsule()
                            .fill(tint ?? DSColors.bgSurface)
                    )
                    .overlay(
                        Capsule()
                            .stroke(DSColors.borderHairline, lineWidth: 1)
                    )
                    .dsShadow(.subtle)
            }
            .buttonStyle(.dsPressScale)

        case .frosted:
            Button(action: action) {
                labelContent
            }
            .glassEffect(
                .regular
                    .tint(tint ?? Color.clear)
                    .interactive()
            )

        case .accent:
            Button(action: action) {
                labelContent
                    .background(
                        Capsule()
                            .fill(tint ?? palette.primary)
                    )
            }
            .buttonStyle(.dsPressScale)
        }
    }
}

#Preview {
    HStack(spacing: DSSpacing.md) {
        UtilityButton(action: {}, icon: "plus", variant: .surface)
        UtilityButton(action: {}, icon: "chevron.left", variant: .frosted)
        UtilityButton(action: {}, icon: "heart.fill", variant: .accent)
    }
    .padding()
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
