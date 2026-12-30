import Foundation

struct AuthValidation: Equatable {
    let email: String
    let password: String
    let confirmPassword: String

    var normalizedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isEmailValid: Bool {
        let value = normalizedEmail
        guard !value.isEmpty,
              value.rangeOfCharacter(from: .whitespacesAndNewlines) == nil else {
            return false
        }

        let pattern = #"^[A-Z0-9a-z._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,64}$"#
        guard value.range(of: pattern, options: .regularExpression) != nil else {
            return false
        }

        let parts = value.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2 else { return false }

        let local = parts[0]
        let domain = parts[1]

        return !local.hasPrefix(".")
            && !local.hasSuffix(".")
            && !local.contains("..")
            && !domain.hasPrefix(".")
            && !domain.hasSuffix(".")
            && !domain.contains("..")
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
