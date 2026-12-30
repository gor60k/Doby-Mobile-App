import SwiftUI

/// Единые параметры анимаций дизайн-системы (одна кривая ease-out, короткие предсказуемые длительности).
enum DSMotion {
    /// Быстрая реакция на нажатие, переключение сегментов и чипсов (`160 ms`)
    static let fast: Animation = .timingCurve(0.22, 1, 0.36, 1, duration: 0.16)

    /// Стандартные переходы интерфейса, раскрытие секций, смена слайда (`220 ms`)
    static let standard: Animation = .timingCurve(0.22, 1, 0.36, 1, duration: 0.22)

    /// Появление листов и смена экранов (`300 ms`)
    static let entrance: Animation = .timingCurve(0.22, 1, 0.36, 1, duration: 0.30)

    /// Деликатный масштаб при нажатии на кнопку или карточку
    static let pressScale: CGFloat = 0.98

    /// Плавное появление загруженных изображений (`180 ms`)
    static let imageFadeDuration: TimeInterval = 0.18

    /// Длительность цикла shimmer-скелетона (`1.4 s`)
    static let shimmerDuration: TimeInterval = 1.4

    /// Возвращает `nil`, если у пользователя включён системный режим `Reduce Motion`.
    static func resolved(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }

    /// Выполняет `withAnimation` с учётом `accessibilityReduceMotion`.
    static func withMotion(
        _ animation: Animation = standard,
        reduceMotion: Bool,
        _ body: () -> Void
    ) {
        if reduceMotion {
            body()
        } else {
            withAnimation(animation, body)
        }
    }
}

/// Универсальный стиль нажатия дизайн-системы: лёгкий масштаб + затемнение с учётом `Reduce Motion`.
struct DSPressScaleButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let scale: CGFloat
    let pressedOpacity: Double

    init(
        scale: CGFloat = DSMotion.pressScale,
        pressedOpacity: Double = 0.92
    ) {
        self.scale = scale
        self.pressedOpacity = pressedOpacity
    }

    func makeBody(configuration: Configuration) -> some View {
        let isPressed = configuration.isPressed
        configuration.label
            .scaleEffect(isPressed && !reduceMotion ? scale : 1)
            .opacity(isPressed ? pressedOpacity : 1)
            .animation(
                DSMotion.resolved(DSMotion.fast, reduceMotion: reduceMotion),
                value: isPressed
            )
    }
}

extension ButtonStyle where Self == DSPressScaleButtonStyle {
    static var dsPressScale: DSPressScaleButtonStyle {
        DSPressScaleButtonStyle()
    }
}
