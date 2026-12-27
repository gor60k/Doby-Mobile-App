import SwiftUI

enum PrimaryButtonSize {
    /// Основная CTA-кнопка — высота 50 pt (`Headline`, 17 pt SemiBold)
    case large
    /// Вторичная / компактная кнопка — высота 44 pt (`Callout`, 15 pt Medium)
    case medium
    /// Малая кнопка — высота 36 pt (`Footnote`, 13 pt Medium)
    case small

    var textStyle: DSTextStyle {
        switch self {
        case .large: .headline
        case .medium: .callout
        case .small: .footnote
        }
    }

    var font: Font {
        textStyle.font
    }

    var minHeight: CGFloat {
        switch self {
        case .large: DSSpacing.primaryButtonHeight
        case .medium: DSSpacing.mediumButtonHeight
        case .small: DSSpacing.chipHeight
        }
    }

    var verticalPadding: CGFloat {
        switch self {
        case .large: 14
        case .medium: 10
        case .small: 6
        }
    }

    var horizontalPadding: CGFloat {
        switch self {
        case .large: DSSpacing.lg
        case .medium: DSSpacing.md
        case .small: DSSpacing.sm
        }
    }

    var cornerRadius: CGFloat {
        switch self {
        case .large, .medium: DSRadius.md
        case .small: DSRadius.sm
        }
    }
}

enum PrimaryButtonVariant {
    /// Фирменный акцент (`palette.primary` + контрастный `palette.onPrimary`)
    case primary
    /// Тёплый нейтральный (`DSColors.bgGrouped` + `DSColors.textPrimary`)
    case secondary
    /// Тёмный инк (`DSColors.darkButtonBackground` + `DSColors.darkButtonForeground`)
    case dark
    /// Прозрачная текстовая кнопка (`palette.ink`)
    case ghost
}
