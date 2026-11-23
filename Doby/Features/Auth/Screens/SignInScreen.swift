import SwiftUI
import AuthenticationServices

struct SignInScreen: View {

    @Environment(PrimaryColorService.self) private var primaryColorService
    @Environment(SessionService.self) private var sessionService
    @Environment(AuthRouter.self) private var authRouter

    @State private var viewModel: AuthViewModel

    @State private var didEditEmail = false
    @State private var didEditPassword = false

    init(viewModel: AuthViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private func login() {
        Task {
            await viewModel.login()

            if viewModel.actionError == nil {
                sessionService.setAuthenticated(true)
            }
        }
    }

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
                        isValid: viewModel.isEmailValid,
                        showsError: didEditEmail,
                        errorText: viewModel.isEmailValid
                            ? ""
                            : "Некорректный email",
                        email: $viewModel.email
                    )
                    .onChange(of: viewModel.email) { _, _ in
                        didEditEmail = true
                    }

                    VStack(alignment: .trailing, spacing: 10) {

                        AuthPasswordFieldView(
                            title: "Введите пароль",
                            placeholder: "Пароль не менее 8 символов",
                            isValid: viewModel.isLoginPasswordValid,
                            showsError: didEditPassword,
                            errorText: viewModel.isLoginPasswordValid
                                ? nil
                                : "Минимум 8 символов",
                            password: $viewModel.password
                        )
                        .onChange(of: viewModel.password) { _, _ in
                            didEditPassword = true
                        }

                        Button("Забыли пароль?") {
                            // TODO: Восстановление пароля
                        }
                        .buttonStyle(.plain)
                        .foregroundColor(primaryColorService.primaryColor.color)
                        .font(.system(.subheadline, design: .rounded))
                        .underline()
                    }

                    PrimaryButton(
                        title: viewModel.isLoading ? "Входим..." : "Войти",
                        isEnabled: viewModel.isLoginFormValid &&
                            !viewModel.isLoading,
                        action: login
                    )

                    AuthBottomBarView(
                        openSignUp: {
                            authRouter.push(.signUp)
                        }
                    )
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
        .scrollDismissesKeyboard(.interactively)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .errorAlert(
            Binding(
                get: {
                    viewModel.actionError
                },
                set: { newValue in
                    if newValue == nil {
                        viewModel.clearActionError()
                    }
                }
            )
        )
    }
}
