import SwiftUI

struct AppRootView: View {
    @State private var showLaunchSplash = true

    var body: some View {
        ZStack {
            CurrentFlowView()
                .accessibilityHidden(showLaunchSplash)

            if showLaunchSplash {
                AppLaunchSplashView {
                    showLaunchSplash = false
                }
                .zIndex(100)
            }
        }
    }
}
