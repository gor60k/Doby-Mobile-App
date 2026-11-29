import SwiftUI
import _AuthenticationServices_SwiftUI

struct SignInContentView: View {
    let validation: AuthValidation
    let actions: AuthFormActions
    
    @Binding var email: String
    @Binding var password: String
    
    let isLoading: Bool
    
    @State private var didEditEmail: Bool = false
    @State private var didEditPassword: Bool = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {

                AuthHeaderView(
                    title: "C возвращением",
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
                            // TODO: Восстановление пароля
                        }
                        .buttonStyle(.plain)
//                        .foregroundColor(primaryColorService.primaryColor.color)
                        .font(.system(.subheadline, design: .rounded))
                        .underline()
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
                    onRequest: { request in
                        // TODO: Настроить Apple Sign In
                    },
                    onCompletion: { result in
                        // TODO: Обработать результат авторизации
                    }
                )
                .frame(height: 54)
                .signInWithAppleButtonStyle(.black)
                .clipShape(RoundedRectangle(cornerRadius: 25))

                PrimaryButton(
                    title: "Войти с Telegram",
                    isEnabled: true,
                    action: {},
                    buttonColor: Color("TelegramBlue")
                )
            }
            .padding(.horizontal)
        }
    }
}
