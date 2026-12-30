import SwiftUI
import Observation

@Observable
final class ThemeService {
    private let defaults: UserDefaults?

    var theme: AppTheme {
        didSet {
            defaults?.set(theme.rawValue, forKey: "theme")
        }
    }
    
    init() {
        self.defaults = .standard
        let savedTheme = UserDefaults.standard.string(forKey: "theme") ?? AppTheme.system.rawValue
        self.theme = AppTheme(rawValue: savedTheme) ?? .system
    }

    init(theme: AppTheme, defaults: UserDefaults? = nil) {
        self.defaults = defaults
        self.theme = theme
    }
    
    var colorScheme: ColorScheme? {
        switch theme {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
