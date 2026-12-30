import SwiftUI

/// Единые параметры анимаций дизайн-системы (одна кривая ease-out, короткие предсказуемые длительности).
enum DSMotion {
    /// Быстрая реакция на нажатие, переключение сегментов и чипсов (`160 ms`)
    static let fast: Animation = .timingCurve(0.22, 1, 0.36, 1, duration: 0.16)

    /// Стандартные переходы интерфейса, раскрытие секций, смена слайда (`220 ms`)
    static let standard: Animation = .timingCurve(0.22, 1, 0.36, 1, duration: 0.22)

    /// Появление листов и смена экранов (`300 ms`)
    static let entrance: Animation = .timingCurve(0.22, 1, 0.36, 1, duration: 0.30)

    /// Деликатный масштаб при нажатии на кнопку
    static let pressScale: CGFloat = 0.98
}
