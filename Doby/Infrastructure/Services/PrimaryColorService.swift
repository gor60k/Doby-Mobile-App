import SwiftUI
import Observation

@Observable
final class PrimaryColorService {
    private static let storageKey = "primaryColor"

    private let defaults: UserDefaults?

    var primaryColor: AppPrimaryColor {
        didSet {
            guard oldValue != primaryColor else { return }
            defaults?.set(primaryColor.rawValue, forKey: Self.storageKey)
        }
    }

    /// Активная семантическая акцентная палитра (Honey Amber / Sky Blue / Forest Teal).
    var palette: DSAccentPalette {
        primaryColor.palette
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let saved = defaults.string(forKey: Self.storageKey)
        self.primaryColor = AppPrimaryColor(rawValue: saved ?? "") ?? .yellow
    }

    init(primaryColor: AppPrimaryColor, defaults: UserDefaults? = nil) {
        self.defaults = defaults
        self.primaryColor = primaryColor
    }

    func setPrimaryColor(_ newColor: AppPrimaryColor) {
        guard primaryColor != newColor else { return }
        primaryColor = newColor
    }
}
