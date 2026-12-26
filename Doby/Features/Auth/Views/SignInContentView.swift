import SwiftUI
import AuthenticationServices

struct SignInContentView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(PrimaryColorService.self) private var primaryColorService

    let validation: AuthValidation
    let actions: AuthFormActions
    
    @Binding var email: String
    @Binding var password: String
    
    let isLoading: Bool
    
    @State private var didEditEmail: Bool = false
    @State private var didEditPassword: Bool = false
    @State private var comingSoonMessage: String?
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {

                AuthHeaderView(
                    title: "С возвращением",
                    subtitle: "Войдите, чтобы продолжить пользоваться приложением"
                )

                VStack(spacing: 16) {

                    AuthEmailFieldView(
                        title: "Введите ваш Email",
                        isValid: validation.isEmailValid,
                        showsError: didEditEmail,
                        errorText: validation.isEmailValid
                            ? ""
                            : "Некорректный email",
                        email: $email
                    )
                    .onChange(of: email) { _, _ in
                        didEditEmail = true
                    }

                    VStack(alignment: .trailing, spacing: 10) {

                        AuthPasswordFieldView(
                            title: "Введите пароль",
                            placeholder: "Пароль не менее 8 символов",
                            isValid: validation.isLoginPasswordValid,
                            showsError: didEditPassword,
                            errorText: validation.isLoginPasswordValid
                                ? nil
                                : "Минимум 8 символов",
                            password: $password
                        )
                        .onChange(of: password) { _, _ in
                            didEditPassword = true
                        }

                        Button("Забыли пароль?") {
                            comingSoonMessage = "Восстановление пароля появится в ближайшем обновлении."
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(primaryColorService.primaryColor.color)
                        .font(.system(.subheadline, design: .rounded))
                        .underline()
                        .frame(minHeight: 36)
                    }

                    PrimaryButton(
                        title: isLoading ? "Входим..." : "Войти",
                        isEnabled: validation.isLoginFormValid &&
                            !isLoading,
                        action: actions.login
                    )

                    AuthBottomBarView(openSignUp: actions.openSignUp)
                }
                .frame(maxWidth: .infinity)

                DividerLabel(label: "или")

                SignInWithAppleButton(
                    .signIn,
                    onRequest: { _ in },
                    onCompletion: { _ in
                        comingSoonMessage = "Вход через Apple появится в ближайшем обновлении."
                    }
                )
                .frame(height: 54)
                .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
                .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))

                PrimaryButton(
                    title: "Войти с Telegram",
                    isEnabled: true,
                    action: {
                        comingSoonMessage = "Вход через Telegram появится в ближайшем обновлении."
                    },
                    buttonColor: Color("TelegramBlue")
                )
            }
            .padding(.horizontal)
        }
        .alert(
            "Скоро будет доступно",
            isPresented: Binding(
                get: { comingSoonMessage != nil },
                set: { if !$0 { comingSoonMessage = nil } }
            ),
            presenting: comingSoonMessage
        ) { _ in
            Button("ОК", role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }
}
