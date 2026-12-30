import SwiftUI

@main
struct dobyApp: App {
    private let appContainer = AppContainer()

    @State private var themeService = ThemeService()
    @State private var primaryColorService = PrimaryColorService()

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .appEnvironment(
                    container: appContainer,
                    themeService: themeService,
                    primaryColorService: primaryColorService
                )
        }
    }
}
