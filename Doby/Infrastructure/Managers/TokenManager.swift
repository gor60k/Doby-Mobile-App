import Foundation

actor TokenManager {
    private var refreshTask: Task<String, Error>?

    private let authAPI: AuthAPIProtocol
    private let keychainService: KeychainService
    private let sessionService: SessionService
    private let onSessionInvalidated: (@Sendable (String?) async -> Void)?

    init(
        authAPI: AuthAPIProtocol,
        keychainService: KeychainService,
        sessionService: SessionService,
        onSessionInvalidated: (@Sendable (String?) async -> Void)? = nil
    ) {
        self.authAPI = authAPI
        self.keychainService = keychainService
        self.sessionService = sessionService
        self.onSessionInvalidated = onSessionInvalidated
    }

    func getValidToken() async -> String? {
        if let task = refreshTask {
            return try? await task.value
        }
        return await keychainService.getToken(for: .accessToken)
    }

    func refreshTokenIfNeeded(failedToken: String?) async throws -> String {
        if let task = refreshTask {
            return try await task.value
        }

        if let failedToken,
           let currentToken = await keychainService.getToken(for: .accessToken),
           currentToken != failedToken {
            return currentToken
        }

        return try await refreshToken()
    }

    func refreshToken() async throws -> String {
        if let task = refreshTask {
            return try await task.value
        }

        let task = Task<String, Error> {
            guard let refreshToken = await keychainService.getToken(for: .refreshToken) else {
                await invalidateSession()
                throw AppError.unauthorized(message: nil)
            }

            do {
                let request = RefreshRequest(refresh: refreshToken)
                let response = try await authAPI.refresh(request)

                await keychainService.save(token: response.access, for: .accessToken)
                await keychainService.save(token: response.refresh, for: .refreshToken)

                return response.access
            } catch {
                if shouldInvalidateSession(error) {
                    await invalidateSession()
                }
                throw error
            }
        }

        refreshTask = task
        defer { refreshTask = nil }
        return try await task.value
    }

    private func invalidateSession() async {
        let currentUserUUID = await sessionService.currentUserUUID
        await keychainService.deleteToken(for: .accessToken)
        await keychainService.deleteToken(for: .refreshToken)
        await onSessionInvalidated?(currentUserUUID)
        await sessionService.clear()
    }

    private func shouldInvalidateSession(_ error: Error) -> Bool {
        if case .unauthorized = AppError.from(error) {
            return true
        }
        return false
    }
}
