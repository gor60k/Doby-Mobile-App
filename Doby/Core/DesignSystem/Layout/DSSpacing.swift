import CoreFoundation

/// Сетка отступов 4 pt и базовые метрики компонентов дизайн-системы.
enum DSSpacing {
    // MARK: - 4pt Grid Tokens

    /// 4 pt
    static let xxs: CGFloat = 4
    /// 8 pt
    static let xs: CGFloat = 8
    /// 12 pt
    static let sm: CGFloat = 12
    /// 16 pt — стандартные горизонтальные поля экрана
    static let md: CGFloat = 16
    /// 20 pt
    static let lg: CGFloat = 20
    /// 24 pt
    static let xl: CGFloat = 24
    /// 32 pt
    static let xxl: CGFloat = 32
    /// 40 pt
    static let xxxl: CGFloat = 40

    // MARK: - Semantic Layout & Touch Metrics

    /// Горизонтальные поля экрана (16 pt)
    static let screenHorizontal: CGFloat = md
    /// Минимальная зона касания по iOS HIG (44 pt)
    static let minTouchTarget: CGFloat = 44
    /// Высота основной кнопки CTA (48 pt — на сетке 4 pt)
    static let primaryButtonHeight: CGFloat = 48
    /// Высота средней кнопки (44 pt)
    static let mediumButtonHeight: CGFloat = 44
    /// Высота поля ввода (48 pt)
    static let inputHeight: CGFloat = 48
    /// Высота строки Inset Grouped списка (56 pt)
    static let insetRowHeight: CGFloat = 56
    /// Высота чипса поведения (36 pt)
    static let chipHeight: CGFloat = 36
    /// Высота Segmented Control (40 pt)
    static let controlHeight: CGFloat = 40
}
