import SwiftUI
import Observation

@Observable
final class ThemeService {
    private static let storageKey = "theme"

    private let defaults: UserDefaults?

    var theme: AppTheme {
        didSet {
            guard oldValue != theme else { return }
            defaults?.set(theme.rawValue, forKey: Self.storageKey)
        }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let savedTheme = defaults.string(forKey: Self.storageKey) ?? AppTheme.system.rawValue
        self.theme = AppTheme(rawValue: savedTheme) ?? .system
    }

    init(theme: AppTheme, defaults: UserDefaults? = nil) {
        self.defaults = defaults
        self.theme = theme
    }

    func setTheme(_ newTheme: AppTheme) {
        guard theme != newTheme else { return }
        theme = newTheme
    }

    var colorScheme: ColorScheme? {
        switch theme {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
