import SwiftUI
import AuthenticationServices

struct SignInContentView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dsPalette) private var palette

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
            VStack(alignment: .leading, spacing: DSSpacing.lg) {
                AuthHeaderView(
                    title: "Вход в Doby",
                    subtitle: "Введите почту и пароль от аккаунта"
                )

                VStack(spacing: DSSpacing.md) {
                    AuthEmailFieldView(
                        title: "Почта",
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

                    VStack(alignment: .trailing, spacing: DSSpacing.xxs) {
                        AuthPasswordFieldView(
                            title: "Пароль",
                            placeholder: "Минимум 8 символов",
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
                        .dsTextStyle(.footnote, color: palette.ink)
                        .frame(minHeight: DSSpacing.minTouchTarget)
                        .contentShape(Rectangle())
                    }

                    PrimaryButton(
                        title: isLoading ? "Входим..." : "Войти",
                        isEnabled: validation.isLoginFormValid && !isLoading,
                        action: actions.login
                    )

                    AuthBottomBarView(openSignUp: actions.openSignUp)
                }
                .frame(maxWidth: .infinity)

                DividerLabel(label: "или")

                VStack(spacing: DSSpacing.sm) {
                    SignInWithAppleButton(
                        .signIn,
                        onRequest: { _ in },
                        onCompletion: { _ in
                            comingSoonMessage = "Вход через Apple появится в ближайшем обновлении."
                        }
                    )
                    .frame(height: DSSpacing.primaryButtonHeight)
                    .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
                    .clipShape(RoundedRectangle.ds(DSRadius.md))

                    PrimaryButton(
                        title: "Войти с Telegram",
                        dsIcon: .authTelegram,
                        isEnabled: true,
                        action: {
                            comingSoonMessage = "Вход через Telegram появится в ближайшем обновлении."
                        },
                        variant: .secondary
                    )
                }
            }
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .padding(.bottom, DSSpacing.xl)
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

#Preview("Пустая форма") {
    @Previewable @State var email = ""
    @Previewable @State var password = ""

    SignInContentView(
        validation: AuthValidation(email: email, password: password, confirmPassword: ""),
        actions: AuthFormActions(),
        email: $email,
        password: $password,
        isLoading: false
    )
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}

#Preview("Заполненная") {
    @Previewable @State var email = PreviewFixtures.currentUser.username
    @Previewable @State var password = "DobyPass123"

    SignInContentView(
        validation: AuthValidation(email: email, password: password, confirmPassword: ""),
        actions: AuthFormActions(),
        email: $email,
        password: $password,
        isLoading: false
    )
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    @Previewable @State var email = PreviewFixtures.currentUser.username
    @Previewable @State var password = "DobyPass123"

    SignInContentView(
        validation: AuthValidation(email: email, password: password, confirmPassword: ""),
        actions: AuthFormActions(),
        email: $email,
        password: $password,
        isLoading: false
    )
    .dsCanvasBackground()
    .PreviewAppEnvironment(theme: .dark)
}
