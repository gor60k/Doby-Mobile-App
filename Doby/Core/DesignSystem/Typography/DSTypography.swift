import SwiftUI

/// Типографическая шкала iOS дизайн-системы Doby (12 стилей).
/// Иерархия строится размером и цветом при сдержанных весах (Regular / Medium / Semibold).
enum DSTextStyle: CaseIterable, Sendable {
    /// 32 / 38 · Semibold · SF Pro · ls -0.3
    case largeTitle
    /// 28 / 34 · Semibold · SF Pro Rounded · ls -0.2
    case display
    /// 22 / 28 · Semibold · SF Pro
    case title2
    /// 19 / 24 · Semibold · SF Pro
    case title3
    /// 19 / 24 · Semibold · SF Pro (табличные цифры)
    case price
    /// 17 / 22 · Semibold · SF Pro
    case headline
    /// 17 / 22 · Semibold · SF Pro Rounded (табличные цифры)
    case statValue
    /// 16 / 22 · Regular · SF Pro
    case body
    /// 15 / 20 · Medium · SF Pro
    case callout
    /// 14 / 19 · Regular · SF Pro
    case subheadline
    /// 13 / 18 · Medium · SF Pro
    case footnote
    /// 12 / 16 · Regular · SF Pro · ls 0.1
    case caption1

    var baseSize: CGFloat {
        switch self {
        case .largeTitle: 32
        case .display: 28
        case .title2: 22
        case .title3, .price: 19
        case .headline, .statValue: 17
        case .body: 16
        case .callout: 15
        case .subheadline: 14
        case .footnote: 13
        case .caption1: 12
        }
    }

    var lineHeight: CGFloat {
        switch self {
        case .largeTitle: 38
        case .display: 34
        case .title2: 28
        case .title3, .price: 24
        case .headline, .statValue, .body: 22
        case .callout: 20
        case .subheadline: 19
        case .footnote: 18
        case .caption1: 16
        }
    }

    var weight: Font.Weight {
        switch self {
        case .largeTitle, .display, .title2, .title3, .price, .headline, .statValue: .semibold
        case .callout, .footnote: .medium
        case .body, .subheadline, .caption1: .regular
        }
    }

    var design: Font.Design {
        switch self {
        case .display, .statValue: .rounded
        default: .default
        }
    }

    var tracking: CGFloat {
        switch self {
        case .largeTitle: -0.3
        case .display: -0.2
        case .caption1: 0.1
        default: 0
        }
    }

    var relativeTextStyle: Font.TextStyle {
        switch self {
        case .largeTitle: .largeTitle
        case .display: .title
        case .title2: .title2
        case .title3, .price: .title3
        case .headline, .statValue: .headline
        case .body: .body
        case .callout: .callout
        case .subheadline: .subheadline
        case .footnote: .footnote
        case .caption1: .caption
        }
    }

    var usesMonospacedDigits: Bool {
        switch self {
        case .price, .statValue: true
        default: false
        }
    }

    /// Дополнительный межстрочный интервал с учётом базовой высоты шрифта.
    var lineSpacing: CGFloat {
        max(0, (lineHeight - baseSize) * 0.5)
    }

    /// Немасштабируемый `Font` для контекстов, где требуется значение `Font` напрямую.
    var font: Font {
        let base = Font.system(size: baseSize, weight: weight, design: design)
        return usesMonospacedDigits ? base.monospacedDigit() : base
    }
}

// MARK: - Dynamic Type ViewModifier

struct DSTextStyleModifier: ViewModifier {
    let style: DSTextStyle
    let color: Color?
    let weight: Font.Weight?

    @ScaledMetric private var scaledSize: CGFloat

    init(style: DSTextStyle, color: Color? = nil, weight: Font.Weight? = nil) {
        self.style = style
        self.color = color
        self.weight = weight
        _scaledSize = ScaledMetric(
            wrappedValue: style.baseSize,
            relativeTo: style.relativeTextStyle
        )
    }

    private var resolvedFont: Font {
        let base = Font.system(size: scaledSize, weight: weight ?? style.weight, design: style.design)
        return style.usesMonospacedDigits ? base.monospacedDigit() : base
    }

    private var resolvedLineSpacing: CGFloat {
        let scale = style.baseSize > 0 ? scaledSize / style.baseSize : 1
        return style.lineSpacing * scale
    }

    func body(content: Content) -> some View {
        if let color {
            content
                .font(resolvedFont)
                .tracking(style.tracking)
                .lineSpacing(resolvedLineSpacing)
                .foregroundStyle(color)
        } else {
            content
                .font(resolvedFont)
                .tracking(style.tracking)
                .lineSpacing(resolvedLineSpacing)
        }
    }
}

extension View {
    /// Применяет типографический стиль дизайн-системы с поддержкой Dynamic Type.
    func dsTextStyle(_ style: DSTextStyle, color: Color? = nil, weight: Font.Weight? = nil) -> some View {
        modifier(DSTextStyleModifier(style: style, color: color, weight: weight))
    }
}
