import Foundation

struct AuthValidation: Equatable {
    let email: String
    let password: String
    let confirmPassword: String

    var normalizedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isEmailValid: Bool {
        normalizedEmail.contains("@") && normalizedEmail.contains(".")
    }

    var isPasswordLengthValid: Bool {
        password.count >= 8
    }

    var isPasswordConfirmed: Bool {
        password == confirmPassword
    }

    var isLoginPasswordValid: Bool {
        isPasswordLengthValid
    }

    var isRegisterPasswordValid: Bool {
        isPasswordLengthValid && isPasswordConfirmed
    }

    var isLoginFormValid: Bool {
        isEmailValid && isLoginPasswordValid
    }

    var isRegisterFormValid: Bool {
        isEmailValid && isRegisterPasswordValid
    }
}
