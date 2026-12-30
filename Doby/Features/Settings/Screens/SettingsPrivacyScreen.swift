import SwiftUI

struct SettingsPrivacyScreen: View {
    @Environment(\.dsPalette) private var palette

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
                header: PrimaryFormSectionHeader(title: "Смена пароля"),
                footer: Text("Новый пароль должен содержать не менее 8 символов")
            ) {
                SecureField("Старый пароль", text: $viewModel.password)
                    .textContentType(.password)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Новый пароль", text: $viewModel.newPassword)
                    .textContentType(.newPassword)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Повторите пароль", text: $viewModel.confirmNewPassword)
                    .textContentType(.newPassword)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            .listRowBackground(DSColors.bgSurface)

            Section {
                PrimaryButton(
                    title: "Сменить пароль",
                    isEnabled: canSubmit,
                    action: { isComingSoonPresented = true }
                )
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
        }
        .scrollContentBackground(.hidden)
        .dsCanvasBackground()
        .tint(palette.ink)
        .navigationTitle("Безопасность")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Скоро будет доступно", isPresented: $isComingSoonPresented) {
            Button("ОК", role: .cancel) {}
        } message: {
            Text("Смена пароля появится в ближайшем обновлении приложения.")
        }
    }
}

#Preview("Безопасность") {
    NavigationStack {
        SettingsPrivacyScreen()
    }
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    NavigationStack {
        SettingsPrivacyScreen()
    }
    .PreviewAppEnvironment(theme: .dark)
}
