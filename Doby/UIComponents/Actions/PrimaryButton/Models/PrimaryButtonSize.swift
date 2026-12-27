import SwiftUI

enum PrimaryButtonSize {
    /// Основная CTA-кнопка — высота 48 pt (`Headline`, 17 pt Semibold)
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

    var minHeight: CGFloat {
        switch self {
        case .large: DSSpacing.primaryButtonHeight
        case .medium: DSSpacing.mediumButtonHeight
        case .small: DSSpacing.chipHeight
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
    /// Нейтральный вторичный (`DSColors.bgGrouped` + `DSColors.textPrimary`)
    case secondary
    /// Контрастная тёмная кнопка (`DSColors.darkButtonBackground` + `DSColors.darkButtonForeground`)
    case dark
    /// Прозрачная текстовая кнопка (`palette.ink`)
    case ghost
}
