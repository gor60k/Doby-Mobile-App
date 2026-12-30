import SwiftUI
import Observation

@Observable
final class PrimaryColorService {
    private let defaults: UserDefaults?

    var primaryColor: AppPrimaryColor {
        didSet {
            defaults?.set(primaryColor.rawValue, forKey: "primaryColor")
        }
    }

    /// Активная семантическая акцентная палитра (Honey Amber / Sky Blue / Forest Teal).
    var palette: DSAccentPalette {
        primaryColor.palette
    }
    
    init() {
        self.defaults = .standard
        let saved = UserDefaults.standard.string(forKey: "primaryColor")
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
