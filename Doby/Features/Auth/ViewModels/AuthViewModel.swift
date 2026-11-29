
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

    func register() async {
        var validation = validation
        
        guard validation.isEmailValid else {
            setValidationError("Введите корректный email")
            return
        }

        guard validation.isRegisterPasswordValid else {
            setValidationError(
                "Пароли не совпадают или слишком короткие"
            )
            return
        }

        let input = RegisterInput(
            username: validation.normalizedEmail,
            password: password
        )

        await perform {
            try await self.repository.register(input: input)
        }
    }

    func login() async {
        let validation = validation
        
        guard validation.isEmailValid else {
            setValidationError("Введите корректный email")
            return
        }
        
        guard validation.isLoginPasswordValid else {
            setValidationError(
                "Введите пароль длиной не менее 8 символов"
            )
            return
        }

        let input = LoginInput(
            username: validation.normalizedEmail,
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
