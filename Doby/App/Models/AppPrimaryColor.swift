import SwiftUI

enum AppPrimaryColor: String, CaseIterable {
    case yellow = "Желтый"
    case green = "Зеленый"
    case blue = "Голубой"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .yellow: return .primaryYellow
        case .blue: return .primaryBlue
        case .green: return .primaryGreen
        }
    }

    /// Полная семантическая палитра с WCAG-контрастными токенами для Light и Dark тем.
    var palette: DSAccentPalette {
        switch self {
        case .yellow: return .honeyAmber
        case .blue: return .skyBlue
        case .green: return .forestTeal
        }
    }

    /// Отображаемое название цвета на русском.
    var displayTitle: String {
        switch self {
        case .yellow: return "Янтарный"
        case .blue: return "Небесный"
        case .green: return "Хвойный"
        }
    }

    /// Название пресета из дизайн-системы.
    var presetTitle: String {
        switch self {
        case .yellow: return "Жёлтый"
        case .blue: return "Голубой"
        case .green: return "Зелёный"
        }
    }
}
