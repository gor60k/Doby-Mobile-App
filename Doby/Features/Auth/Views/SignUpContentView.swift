import SwiftUI

struct SignUpContentView: View {
    let validation: AuthValidation
    let actions: AuthFormActions

    @Binding var email: String
    @Binding var password: String
    @Binding var confirmPassword: String

    let isLoading: Bool

    @State private var didEditEmail: Bool = false
    @State private var didEditPassword: Bool = false
    @State private var didEditConfirmPassword: Bool = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: DSSpacing.lg) {
                AuthHeaderView(
                    title: "Создать аккаунт",
                    subtitle: "Укажите почту и придумайте пароль"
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

                    AuthPasswordFieldView(
                        title: "Пароль",
                        placeholder: "Минимум 8 символов",
                        isValid: validation.isPasswordLengthValid,
                        showsError: didEditPassword,
                        errorText: validation.isPasswordLengthValid
                            ? nil
                            : "Минимум 8 символов",
                        textContentType: .newPassword,
                        password: $password
                    )
                    .onChange(of: password) { _, _ in
                        didEditPassword = true
                    }

                    AuthPasswordFieldView(
                        title: "Повторите пароль",
                        placeholder: "Пароль",
                        isValid: validation.isPasswordConfirmed,
                        showsError: didEditConfirmPassword,
                        errorText: validation.isPasswordConfirmed
                            ? nil
                            : "Пароли не совпадают",
                        textContentType: .newPassword,
                        password: $confirmPassword
                    )
                    .onChange(of: confirmPassword) { _, _ in
                        didEditConfirmPassword = true
                    }

                    PrimaryButton(
                        title: isLoading
                            ? "Регистрируемся..."
                            : "Зарегистрироваться",
                        isEnabled: validation.isRegisterFormValid && !isLoading,
                        action: actions.register
                    )
                    .padding(.top, DSSpacing.xs)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .padding(.bottom, DSSpacing.xl)
        }
    }
}

#Preview("Пустая форма") {
    @Previewable @State var email = ""
    @Previewable @State var password = ""
    @Previewable @State var confirmPassword = ""

    SignUpContentView(
        validation: AuthValidation(email: email, password: password, confirmPassword: confirmPassword),
        actions: AuthFormActions(),
        email: $email,
        password: $password,
        confirmPassword: $confirmPassword,
        isLoading: false
    )
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}

#Preview("Заполненная") {
    @Previewable @State var email = PreviewFixtures.currentUser.username
    @Previewable @State var password = "DobyPass123"
    @Previewable @State var confirmPassword = "DobyPass123"

    SignUpContentView(
        validation: AuthValidation(email: email, password: password, confirmPassword: confirmPassword),
        actions: AuthFormActions(),
        email: $email,
        password: $password,
        confirmPassword: $confirmPassword,
        isLoading: false
    )
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    @Previewable @State var email = PreviewFixtures.currentUser.username
    @Previewable @State var password = "DobyPass123"
    @Previewable @State var confirmPassword = "DobyPass123"

    SignUpContentView(
        validation: AuthValidation(email: email, password: password, confirmPassword: confirmPassword),
        actions: AuthFormActions(),
        email: $email,
        password: $password,
        confirmPassword: $confirmPassword,
        isLoading: false
    )
    .dsCanvasBackground()
    .PreviewAppEnvironment(theme: .dark)
}
