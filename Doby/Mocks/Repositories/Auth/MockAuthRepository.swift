import os

final class MockAuthRepository: AuthRepositoryProtocol {
    private let error: Error?

    init(error: Error? = nil) {
        self.error = error
    }

    func register(input: RegisterInput) async throws {
        if let error { throw error }
    }

    func login(input: LoginInput) async throws {
        if let error { throw error }
    }

    func logout() async throws {
        if let error { throw error }
    }

    func refresh(input: RefreshInput) async throws {
        if let error { throw error }
    }
}

