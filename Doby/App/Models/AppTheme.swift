import SwiftUI

enum AppTheme: String, CaseIterable {
    case system = "Системная"
    case light = "Светлая"
    case dark = "Темная"

    /// Отображаемое название темы (сохраняет `rawValue` для совместимости с `UserDefaults`).
    var displayTitle: String {
        switch self {
        case .system: "Системная"
        case .light: "Светлая"
        case .dark: "Тёмная"
        }
    }
}
