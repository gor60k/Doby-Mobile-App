import SwiftUI

struct SettingsNotificationsScreen: View {
    var body: some View {
        ContentUnavailableView(
            "Уведомления скоро появятся",
            systemImage: "bell.badge",
            description: Text("Здесь можно будет настраивать push-уведомления о заказах и сообщениях")
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .dsCanvasBackground()
        .navigationTitle("Уведомления")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("Уведомления") {
    NavigationStack {
        SettingsNotificationsScreen()
    }
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    NavigationStack {
        SettingsNotificationsScreen()
    }
    .PreviewAppEnvironment(theme: .dark)
}
