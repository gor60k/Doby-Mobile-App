import SwiftUI
import UIKit

/// Семантические цветовые токены дизайн-системы Doby (чистая нейтральная Light + Graphite Dark).
enum DSColors {
    // MARK: - Backgrounds & Surfaces

    /// Фон списков и экранов (`#F7F7F8` / `#0F0F11`)
    static let bgCanvas = Color.dsDynamic(light: 0xF7F7F8, dark: 0x0F0F11)

    /// Поверхность карточек, листов, полей ввода и чистых экранов (`#FFFFFF` / `#1C1C1F`)
    static let bgSurface = Color.dsDynamic(light: 0xFFFFFF, dark: 0x1C1C1F)

    /// Трек Segmented Control, вторичные кнопки, сгруппированные подложки (`#EFEFF2` / `#27272B`)
    static let bgGrouped = Color.dsDynamic(light: 0xEFEFF2, dark: 0x27272B)

    /// Полупрозрачная вуаль матового стекла поверх фото (`#FFFFFF@34%` / `#1C1C1F@28%`)
    static let bgFrosted = Color.dsDynamic(
        light: 0xFFFFFF, lightAlpha: 0.34,
        dark: 0x1C1C1F, darkAlpha: 0.28
    )

    /// Фон панели вкладок (`#FFFFFF@94%` / `#141416@92%`)
    static let bgTabBar = Color.dsDynamic(
        light: 0xFFFFFF, lightAlpha: 0.94,
        dark: 0x141416, darkAlpha: 0.92
    )

    // MARK: - Text

    /// Основной текст (`#111114` / `#F4F4F6`)
    static let textPrimary = Color.dsDynamic(light: 0x111114, dark: 0xF4F4F6)

    /// Вторичный текст (`#5A5A63` / `#A1A1AA`)
    static let textSecondary = Color.dsDynamic(light: 0x5A5A63, dark: 0xA1A1AA)

    /// Подписи, плейсхолдеры и метаданные — WCAG AA ≥ 4.5:1 на всех поверхностях (`#65656F` / `#94949E`)
    static let textMuted = Color.dsDynamic(light: 0x65656F, dark: 0x94949E)

    /// Инверсный текст (`#FFFFFF` / `#111114`)
    static let textInverse = Color.dsDynamic(light: 0xFFFFFF, dark: 0x111114)

    // MARK: - Borders & Dividers

    /// Тонкий разделитель и обводка карточек (`#111114@8%` / `#FFFFFF@10%`)
    static let borderHairline = Color.dsDynamic(
        light: 0x111114, lightAlpha: 0.08,
        dark: 0xFFFFFF, darkAlpha: 0.10
    )

    /// Обводка Frosted-карточек поверх фото (`#FFFFFF@80%` / `#FFFFFF@22%`)
    static let borderGlass = Color.dsDynamic(
        light: 0xFFFFFF, lightAlpha: 0.80,
        dark: 0xFFFFFF, darkAlpha: 0.22
    )

    /// Мягкое затемнение (scrim) (`#111114@14%` / `#000000@42%`)
    static let scrimDark = Color.dsDynamic(
        light: 0x111114, lightAlpha: 0.14,
        dark: 0x000000, darkAlpha: 0.42
    )

    /// Неактивная точка индикатора страниц (`#D4D4DA` / `#3E3E45`)
    static let indicatorInactive = Color.dsDynamic(light: 0xD4D4DA, dark: 0x3E3E45)

    // MARK: - Dark CTA Button

    /// Фон тёмной кнопки (`ButtonStyle.dark`) (`#111114` / `#F4F4F6`)
    static let darkButtonBackground = Color.dsDynamic(light: 0x111114, dark: 0xF4F4F6)

    /// Текст тёмной кнопки (`#FFFFFF` / `#111114`)
    static let darkButtonForeground = Color.dsDynamic(light: 0xFFFFFF, dark: 0x111114)

    // MARK: - Semantic Statuses

    /// Верификация / успешно — WCAG AA ≥ 4.5:1 (`#157A42` / `#34C774`)
    static let verified = Color.dsDynamic(light: 0x157A42, dark: 0x34C774)

    /// Мягкий фон верификации / выполненного статуса (`#E9F7EF` / `#142E1F`)
    static let verifiedSoft = Color.dsDynamic(light: 0xE9F7EF, dark: 0x142E1F)

    /// Ошибка / отмена / предупреждение — WCAG AA ≥ 4.5:1 (`#C42B2B` / `#F25C5C`)
    static let danger = Color.dsDynamic(light: 0xC42B2B, dark: 0xF25C5C)

    /// Мягкий фон ошибки / предупреждения (`#FDECEC` / `#331618`)
    static let dangerSoft = Color.dsDynamic(light: 0xFDECEC, dark: 0x331618)

    /// Звезда рейтинга (`#F5B82E` / `#F7C948`)
    static let star = Color.dsDynamic(light: 0xF5B82E, dark: 0xF7C948)
}

// MARK: - Dynamic Color Factory

extension Color {
    static func dsDynamic(
        light: UInt32,
        lightAlpha: CGFloat = 1,
        dark: UInt32,
        darkAlpha: CGFloat = 1
    ) -> Color {
        Color(uiColor: UIColor { traits in
            if traits.userInterfaceStyle == .dark {
                return UIColor.dsHex(dark, alpha: darkAlpha)
            }
            return UIColor.dsHex(light, alpha: lightAlpha)
        })
    }

    static func dsHex(_ hex: UInt32, alpha: CGFloat = 1) -> Color {
        Color(uiColor: UIColor.dsHex(hex, alpha: alpha))
    }
}

private extension UIColor {
    static func dsHex(_ hex: UInt32, alpha: CGFloat = 1) -> UIColor {
        let red = CGFloat((hex >> 16) & 0xFF) / 255.0
        let green = CGFloat((hex >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hex & 0xFF) / 255.0
        return UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }
}
