import SwiftUI

struct PrimaryButton: View {
    @Environment(\.dsPalette) private var palette

    let title: String
    let icon: String
    let dsIcon: DSIcon?
    let isEnabled: Bool
    let action: () -> Void
    let buttonColor: Color?
    let foregroundColor: Color?
    let size: PrimaryButtonSize
    let variant: PrimaryButtonVariant

    init(
        title: String,
        icon: String = "",
        dsIcon: DSIcon? = nil,
        isEnabled: Bool = true,
        action: @escaping () -> Void,
        buttonColor: Color? = nil,
        foregroundColor: Color? = nil,
        size: PrimaryButtonSize = .large,
        variant: PrimaryButtonVariant = .primary
    ) {
        self.title = title
        self.icon = icon
        self.dsIcon = dsIcon
        self.isEnabled = isEnabled
        self.action = action
        self.buttonColor = buttonColor
        self.foregroundColor = foregroundColor
        self.size = size
        self.variant = variant
    }

    private var resolvedForeground: Color {
        if !isEnabled {
            return DSColors.textMuted
        }
        if let foregroundColor {
            return foregroundColor
        }
        switch variant {
        case .primary:
            return buttonColor != nil ? .white : palette.onPrimary
        case .secondary:
            return DSColors.textPrimary
        case .dark:
            return DSColors.darkButtonForeground
        case .ghost:
            return palette.ink
        }
    }

    private func resolvedBackground(isPressed: Bool) -> Color {
        if !isEnabled {
            return variant == .ghost ? .clear : DSColors.bgGrouped
        }
        if let buttonColor {
            return isPressed ? buttonColor.opacity(0.85) : buttonColor
        }
        switch variant {
        case .primary:
            return isPressed ? palette.pressed : palette.primary
        case .secondary:
            return isPressed ? DSColors.bgGrouped.opacity(0.75) : DSColors.bgGrouped
        case .dark:
            return isPressed ? DSColors.darkButtonBackground.opacity(0.86) : DSColors.darkButtonBackground
        case .ghost:
            return isPressed ? palette.soft : .clear
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: DSSpacing.xs) {
                if let dsIcon {
                    DSIconView(dsIcon, size: size == .small ? 19 : 22)
                } else if !icon.isEmpty {
                    Image(systemName: icon)
                        .font(.system(size: size == .small ? 14 : 16, weight: .semibold))
                }

                Text(title)
                    .dsTextStyle(size.textStyle)
            }
            .frame(maxWidth: .infinity, minHeight: size.minHeight, alignment: .center)
            .padding(.horizontal, size.horizontalPadding)
            .contentShape(RoundedRectangle.ds(size.cornerRadius))
        }
        .buttonStyle(
            DSFlatButtonStyle(
                cornerRadius: size.cornerRadius,
                foreground: resolvedForeground,
                background: resolvedBackground
            )
        )
        .animation(DSMotion.fast, value: isEnabled)
        .disabled(!isEnabled)
    }
}

private struct DSFlatButtonStyle: ButtonStyle {
    let cornerRadius: CGFloat
    let foreground: Color
    let background: (Bool) -> Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(foreground)
            .background(
                RoundedRectangle.ds(cornerRadius)
                    .fill(background(configuration.isPressed))
            )
            .scaleEffect(configuration.isPressed ? DSMotion.pressScale : 1)
            .animation(DSMotion.fast, value: configuration.isPressed)
    }
}

#Preview {
    VStack(spacing: DSSpacing.sm) {
        PrimaryButton(title: "Продолжить", icon: "arrow.right", action: {})
        PrimaryButton(title: "Вторичная кнопка", action: {}, variant: .secondary)
        PrimaryButton(title: "Тёмная кнопка", action: {}, variant: .dark)
        PrimaryButton(title: "Уже есть аккаунт · Войти", action: {}, size: .medium, variant: .ghost)
        PrimaryButton(title: "Неактивная", isEnabled: false, action: {})
    }
    .padding()
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
