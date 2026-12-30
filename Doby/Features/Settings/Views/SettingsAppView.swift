import SwiftUI

struct SettingsAppView: View {
    let appearanceAction: () -> Void
    let privacyAction: () -> Void
    let notificationsAction: () -> Void

    var body: some View {
        Section(
            header: PrimaryFormSectionHeader(title: "Приложение")
        ) {
            Button(action: { appearanceAction() }) {
                FormItemRow(title: "Оформление", icon: .settingsAppearance)
            }
            .buttonStyle(.plain)

            Button(action: { privacyAction() }) {
                FormItemRow(title: "Безопасность", icon: .settingsSecurity)
            }
            .buttonStyle(.plain)

            Button(action: { notificationsAction() }) {
                FormItemRow(title: "Уведомления", icon: .settingsNotifications)
            }
            .buttonStyle(.plain)
        }
    }
}
