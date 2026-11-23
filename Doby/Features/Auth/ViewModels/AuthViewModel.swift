
import Foundation
import Observation

@MainActor
@Observable
final class AuthViewModel: ViewModel {

    // MARK: - Dependencies

    private let repository: AuthRepositoryProtocol

    // MARK: - Form

    var email = ""
    var password = ""
    var confirmPassword = ""

    // MARK: - Validation

    private var normalizedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isEmailValid: Bool {
        normalizedEmail.contains("@") &&
        normalizedEmail.contains(".")
    }

    var isRegisterPasswordValid: Bool {
        !password.isEmpty &&
        password.count >= 8 &&
        password == confirmPassword
    }

    var isLoginPasswordValid: Bool {
        !password.isEmpty &&
        password.count >= 8
    }

    var isRegisterFormValid: Bool {
        isEmailValid && isRegisterPasswordValid
    }

    var isLoginFormValid: Bool {
        isEmailValid && isLoginPasswordValid
    }

    // MARK: - Init

    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - Authentication

    func register() async {
        guard validateEmail() else { return }

        guard isRegisterPasswordValid else {
            setValidationError(
                "Пароли не совпадают или слишком короткие"
            )
            return
        }

        let input = RegisterInput(
            username: normalizedEmail,
            password: password
        )

        await perform {
            try await self.repository.register(input: input)
        }
    }

    func login() async {
        guard validateEmail() else { return }

        guard isLoginPasswordValid else {
            setValidationError(
                "Введите пароль длиной не менее 8 символов"
            )
            return
        }

        let input = LoginInput(
            username: normalizedEmail,
            password: password
        )

        await perform {
            try await self.repository.login(input: input)
        }
    }

    func logout() async {
        await perform {
            try await self.repository.logout()
        }
    }

    // MARK: - Validation Helpers

    private func validateEmail() -> Bool {
        guard isEmailValid else {
            setValidationError("Введите корректный email")
            return false
        }

        return true
    }

    private func setValidationError(_ message: String) {
        setActionError(
            AppError.validation(message: message)
        )
    }
}

// MARK: - Mock

extension AuthViewModel {

    static var mock: AuthViewModel {
        AuthViewModel(
            repository: MockAuthRepository()
        )
    }
}
