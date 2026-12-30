import SwiftUI

/// Полный набор акцентных токенов, гарантирующий WCAG-контраст ≥ 4.5:1
/// в светлой и тёмной темах для каждого цветового пресета.
struct DSAccentPalette: Sendable, Equatable {
    /// Основной акцент (главная кнопка CTA, активный индикатор, бейдж пола)
    let primary: Color
    /// Студийный фон под фото/иллюстрацию питомца
    let studio: Color
    /// Нажатое состояние главной кнопки
    let pressed: Color
    /// Акцентный текст и значения метрик (WCAG ≥ 4.5:1 на всех поверхностях)
    let ink: Color
    /// Цвет текста и иконок поверх `primary`
    let onPrimary: Color
    /// Мягкая акцентная подложка (плитки метрик на белом/графитовом фоне)
    let soft: Color
    /// Мягкий акцентный бейдж (выбранные чипсы, активные статусы)
    let subtle: Color
    /// Тонкая акцентная обводка (теги поведения, активное поле ввода)
    let border: Color

    // MARK: - Presets

    /// Медовый янтарь — основной фирменный пресет
    static let honeyAmber = DSAccentPalette(
        primary: Color.dsDynamic(light: 0xF5B82E, dark: 0xF7C948),
        studio: Color.dsDynamic(light: 0xF5B82E, dark: 0xD49612),
        pressed: Color.dsDynamic(light: 0xD99A14, dark: 0xE0B02E),
        ink: Color.dsDynamic(light: 0x855700, dark: 0xF7C948),
        onPrimary: Color.dsHex(0x111114),
        soft: Color.dsDynamic(light: 0xFFF9EA, dark: 0x262014),
        subtle: Color.dsDynamic(light: 0xFEF0C7, dark: 0x352B15),
        border: Color.dsDynamic(
            light: 0xE0A31A, lightAlpha: 0.65,
            dark: 0xF7C948, darkAlpha: 0.42
        )
    )

    /// Небесно-голубой пресет
    static let skyBlue = DSAccentPalette(
        primary: Color.dsDynamic(light: 0x4AA4E2, dark: 0x5CB4EB),
        studio: Color.dsDynamic(light: 0x4AA4E2, dark: 0x2A76AB),
        pressed: Color.dsDynamic(light: 0x358CC7, dark: 0x469ED6),
        ink: Color.dsDynamic(light: 0x196499, dark: 0x7AC4F2),
        onPrimary: Color.dsHex(0x111114),
        soft: Color.dsDynamic(light: 0xEFF7FE, dark: 0x14212C),
        subtle: Color.dsDynamic(light: 0xDCEFFB, dark: 0x1A3040),
        border: Color.dsDynamic(
            light: 0x4AA4E2, lightAlpha: 0.60,
            dark: 0x5CB4EB, darkAlpha: 0.42
        )
    )

    /// Хвойный бирюзовый пресет
    static let forestTeal = DSAccentPalette(
        primary: Color.dsDynamic(light: 0x2D5E5C, dark: 0x367572),
        studio: Color.dsDynamic(light: 0x2D5E5C, dark: 0x234A48),
        pressed: Color.dsDynamic(light: 0x1B3D3B, dark: 0x2B5E5B),
        ink: Color.dsDynamic(light: 0x1B4340, dark: 0x6EC2BD),
        onPrimary: Color.dsHex(0xFFFFFF),
        soft: Color.dsDynamic(light: 0xEEF6F5, dark: 0x142322),
        subtle: Color.dsDynamic(light: 0xDCEEEB, dark: 0x1B3332),
        border: Color.dsDynamic(
            light: 0x2D5E5C, lightAlpha: 0.50,
            dark: 0x6EC2BD, darkAlpha: 0.42
        )
    )
}

// MARK: - Environment Support

private struct DSPaletteKey: EnvironmentKey {
    static let defaultValue: DSAccentPalette = .honeyAmber
}

extension EnvironmentValues {
    var dsPalette: DSAccentPalette {
        get { self[DSPaletteKey.self] }
        set { self[DSPaletteKey.self] = newValue }
    }
}
