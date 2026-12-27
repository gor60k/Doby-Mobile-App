import SwiftUI

struct SettingsAccountInfoView: View {
    @Binding var email: String
    
    var body: some View {
        Section("Данные аккаунта") {
            LabeledContent("Почта", value: email.isEmpty ? "Не указана" : email)
                .foregroundStyle(DSColors.textSecondary)
        }
    }
}
