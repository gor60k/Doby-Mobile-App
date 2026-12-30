import SwiftUI

struct SettingsNotificationsScreen: View {
    var body: some View {
        ContentUnavailableView {
            Label {
                Text("Уведомления скоро появятся")
            } icon: {
                DSIconView(.settingsNotifications, size: 40)
                    .foregroundStyle(DSColors.textSecondary)
            }
        } description: {
            Text("Здесь можно будет настраивать push-уведомления о заказах и сообщениях")
        }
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
