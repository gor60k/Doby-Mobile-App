import SwiftUI

/// Уровни теней дизайн-системы.
/// В Light — мягкие нейтральные тени; в Dark для карточек и frosted глубина строится через ступени поверхности и hairline.
enum DSShadowStyle {
    /// Карточки списков (`y=2, blur=6, 5%` в Light; в Dark без тени)
    case subtle
    /// Плавающие оверлеи поверх карты (`y=6, blur=16, 8%` в Light)
    case floating
    /// Пины на карте (`y=4, blur=10, 14%` в Light)
    case pin
    /// Тень Frosted-карточки поверх фото (`y=4, blur=14, 6%` в Light; в Dark без тени)
    case frosted

    func shadowColor(for colorScheme: ColorScheme) -> Color {
        switch (self, colorScheme) {
        case (.subtle, .light): Color.dsHex(0x111114, alpha: 0.05)
        case (.subtle, .dark): .clear
        case (.floating, .light): Color.dsHex(0x111114, alpha: 0.08)
        case (.floating, .dark): Color.black.opacity(0.28)
        case (.pin, .light): Color.dsHex(0x111114, alpha: 0.14)
        case (.pin, .dark): Color.black.opacity(0.32)
        case (.frosted, .light): Color.dsHex(0x111114, alpha: 0.06)
        case (.frosted, .dark): .clear
        @unknown default: Color.dsHex(0x111114, alpha: 0.06)
        }
    }

    var radius: CGFloat {
        switch self {
        case .subtle: 6
        case .floating: 16
        case .pin: 10
        case .frosted: 14
        }
    }

    var yOffset: CGFloat {
        switch self {
        case .subtle: 2
        case .floating: 6
        case .pin: 4
        case .frosted: 4
        }
    }
}

private struct DSShadowModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    let style: DSShadowStyle

    func body(content: Content) -> some View {
        content.shadow(
            color: style.shadowColor(for: colorScheme),
            radius: style.radius,
            x: 0,
            y: style.yOffset
        )
    }
}

private struct DSCardSurfaceModifier: ViewModifier {
    let radius: CGFloat
    let hasShadow: Bool

    func body(content: Content) -> some View {
        content
            .background(RoundedRectangle.ds(radius).fill(DSColors.bgSurface))
            .overlay(
                RoundedRectangle.ds(radius)
                    .strokeBorder(DSColors.borderHairline, lineWidth: 1)
            )
            .modifier(OptionalSubtleShadowModifier(enabled: hasShadow))
    }
}

private struct OptionalSubtleShadowModifier: ViewModifier {
    let enabled: Bool

    func body(content: Content) -> some View {
        if enabled {
            content.dsShadow(.subtle)
        } else {
            content
        }
    }
}

/// Полупрозрачная поверхность `Material/iOS Frosted` — используется **только**
/// для оверлей-карточек поверх фото или карты.
private struct DSFrostedSurfaceModifier: ViewModifier {
    let radius: CGFloat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle.ds(radius)
        content
            .background {
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(DSColors.bgFrosted)
                }
            }
            .clipShape(shape)
            .overlay(
                shape.stroke(
                    LinearGradient(
                        colors: [
                            DSColors.borderGlass,
                            DSColors.borderGlass.opacity(0.22)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
            )
            .overlay(shape.stroke(DSColors.borderHairline, lineWidth: 0.5))
            .dsShadow(.frosted)
    }
}

extension View {
    /// Применяет тень дизайн-системы с адаптацией под Light/Dark.
    func dsShadow(_ style: DSShadowStyle) -> some View {
        modifier(DSShadowModifier(style: style))
    }

    /// Стандартная карточка дизайн-системы (`bgSurface` + `1pt borderHairline` + опциональная лёгкая тень в Light).
    func dsCardSurface(
        radius: CGFloat = DSRadius.lg,
        hasShadow: Bool = true
    ) -> some View {
        modifier(DSCardSurfaceModifier(radius: radius, hasShadow: hasShadow))
    }

    /// Полупрозрачная карточка `Material/iOS Frosted` (только для оверлеев поверх фото/карты).
    func dsFrostedSurface(radius: CGFloat = DSRadius.xl) -> some View {
        modifier(DSFrostedSurfaceModifier(radius: radius))
    }

    /// Нейтральный фон экранов со списками (`DSColors.bgCanvas`).
    func dsCanvasBackground() -> some View {
        background(DSColors.bgCanvas.ignoresSafeArea())
    }

    /// Чистый фон экранов без карточной обёртки (`DSColors.bgSurface`, например профиль питомца).
    func dsSurfaceBackground() -> some View {
        background(DSColors.bgSurface.ignoresSafeArea())
    }
}
