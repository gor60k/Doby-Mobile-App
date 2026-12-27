import SwiftUI

/// Скругления Squircle (continuous corners) на сетке 4 pt.
enum DSRadius {
    /// 4 pt — минимальный вложенный радиус
    static let xxs: CGFloat = 4
    /// 8 pt — малые бейджи, внутренние иконки, активный сегмент
    static let xs: CGFloat = 8
    /// 12 pt — плитки метрик, кнопки, поля ввода, Segmented Control
    static let sm: CGFloat = 12
    /// 12 pt — элементы управления (кнопки, поля ввода)
    static let md: CGFloat = 12
    /// 16 pt — карточки списков, превью, Inset Grouped контейнеры
    static let lg: CGFloat = 16
    /// 20 pt — Frosted-шапка профиля, крупные hero-карточки
    static let xl: CGFloat = 20
    /// 28 pt — нижний лист (Bottom Sheet)
    static let sheet: CGFloat = 28
    /// 999 pt — чипсы, пины, капсулы
    static let full: CGFloat = 999

    /// Правило вложенных скруглений: внутренний радиус = внешний − padding (не меньше 4 pt).
    static func nested(outer: CGFloat, padding: CGFloat) -> CGFloat {
        max(xxs, outer - padding)
    }
}

extension RoundedRectangle {
    /// Создаёт скруглённый прямоугольник в стиле iOS Squircle (`.continuous`).
    static func ds(_ radius: CGFloat) -> RoundedRectangle {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
    }
}

extension UnevenRoundedRectangle {
    /// Создаёт нижний лист со скруглением только верхних углов (по умолчанию 28 pt).
    static func dsSheet(_ radius: CGFloat = DSRadius.sheet) -> UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            topLeadingRadius: radius,
            bottomLeadingRadius: 0,
            bottomTrailingRadius: 0,
            topTrailingRadius: radius,
            style: .continuous
        )
    }
}
