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
            VStack(alignment: .leading, spacing: 24) {

                AuthHeaderView(
                    title: "Добро пожаловать!",
                    subtitle: "Зарегистрируйтесь, чтобы продолжить пользоваться приложением"
                )

                VStack(spacing: 16) {

                    PrimaryTextField(
                        title: "Введите ваш Email",
                        isValid: validation.isEmailValid,
                        showsError: didEditEmail,
                        errorText: validation.isEmailValid
                            ? nil
                            : "Некорректный email"
                    ) {
                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .onChange(of: email) { _, _ in
                                didEditEmail = true
                            }
                    }

                    AuthPasswordFieldView(
                        title: "Придумайте пароль",
                        placeholder: "Пароль не менее 8 символов",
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
                        isEnabled: validation.isRegisterFormValid &&
                            !isLoading,
                        action: actions.register
                    )
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}
