import SwiftUI

struct SettingsPrivacyScreen: View {
    @Environment(PrimaryColorService.self) var primaryColorService
    
    @State private var viewModel: SettingsPrivacyViewModel
    
    init() {
        _viewModel = State(initialValue: SettingsPrivacyViewModel())
    }
    
    var body: some View {
        Form {
            Section(header: Text("Смена пароля")) {
                SecureField("Старый пароль", text: $viewModel.password)
                    .textContentType(.password)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Придумайте новый пароль", text: $viewModel.newPassword)
                    .textContentType(.newPassword)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Повторите новый пароль", text: $viewModel.confirmNewPassword)
                    .textContentType(.newPassword)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            
            Button(action: {}) {
                Text("Сменить пароль")
                    .foregroundStyle(primaryColorService.primaryColor.color)
            }
        }
        .navigationTitle("Приватность")
        .navigationBarTitleDisplayMode(.inline)
    }
}
