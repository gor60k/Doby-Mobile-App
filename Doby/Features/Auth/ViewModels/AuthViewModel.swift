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

    var validation: AuthValidation {
        .init(
            email: email,
            password: password,
            confirmPassword: confirmPassword
        )
    }

    // MARK: - Init

    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - Authentication

    @discardableResult
    func register() async -> Bool {
        let validation = validation

        guard validation.isEmailValid else {
            setValidationError("Введите корректный email")
            return false
        }

        guard validation.isRegisterPasswordValid else {
            setValidationError(
                "Пароли не совпадают или слишком короткие"
            )
            return false
        }

        let input = RegisterInput(
            username: validation.normalizedEmail,
            password: password
        )

        return await perform {
            try await self.repository.register(input: input)
        }
    }

    @discardableResult
    func login() async -> Bool {
        let validation = validation

        guard validation.isEmailValid else {
            setValidationError("Введите корректный email")
            return false
        }

        guard validation.isLoginPasswordValid else {
            setValidationError(
                "Введите пароль длиной не менее 8 символов"
            )
            return false
        }

        let input = LoginInput(
            username: validation.normalizedEmail,
            password: password
        )

        return await perform {
            try await self.repository.login(input: input)
        }
    }

    @discardableResult
    func logout() async -> Bool {
        await perform {
            try await self.repository.logout()
        }
    }

    // MARK: - Validation Helpers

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

    static var previewFilled: AuthViewModel {
        let viewModel = AuthViewModel(repository: MockAuthRepository())
        viewModel.email = PreviewFixtures.currentUser.username
        viewModel.password = "DobyPass123"
        viewModel.confirmPassword = "DobyPass123"
        return viewModel
    }
}
