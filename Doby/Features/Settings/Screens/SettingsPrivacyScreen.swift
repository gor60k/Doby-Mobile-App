import SwiftUI

struct SettingsPrivacyScreen: View {
    @Environment(PrimaryColorService.self) var primaryColorService
    
    @State private var viewModel = SettingsPrivacyViewModel()
    @State private var isComingSoonPresented = false

    private var canSubmit: Bool {
        !viewModel.password.isEmpty
            && viewModel.newPassword.count >= 8
            && viewModel.newPassword == viewModel.confirmNewPassword
    }
    
    var body: some View {
        Form {
            Section(
                header: Text("Смена пароля"),
                footer: Text("Новый пароль должен содержать не менее 8 символов.")
            ) {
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
            
            Button {
                isComingSoonPresented = true
            } label: {
                Text("Сменить пароль")
                    .foregroundStyle(canSubmit ? primaryColorService.primaryColor.color : .secondary)
            }
            .disabled(!canSubmit)
        }
        .navigationTitle("Приватность")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Скоро будет доступно", isPresented: $isComingSoonPresented) {
            Button("ОК", role: .cancel) {}
        } message: {
            Text("Смена пароля появится в ближайшем обновлении приложения.")
        }
    }
}
