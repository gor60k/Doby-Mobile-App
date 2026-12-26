import SwiftUI

struct SettingsNotificationsScreen: View {
    var body: some View {
        ContentUnavailableView(
            "Уведомления скоро появятся",
            systemImage: "bell.badge",
            description: Text("Здесь можно будет настраивать push-уведомления о заказах и сообщениях.")
        )
        .navigationTitle("Уведомления")
        .navigationBarTitleDisplayMode(.inline)
    }
}
