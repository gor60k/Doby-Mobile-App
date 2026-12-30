import Foundation
import os

actor TokenManager {
    private var refreshTask: Task<String, Error>?
    private var sessionEpoch: UInt64 = 0

    private let authAPI: AuthAPIProtocol
    private let keychainService: any KeychainServiceProtocol
    private let sessionService: SessionService
    private let onSessionInvalidated: (@Sendable (String?) async -> Void)?
    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "com.doby.app",
        category: "auth"
    )

    init(
        authAPI: AuthAPIProtocol,
        keychainService: any KeychainServiceProtocol,
        sessionService: SessionService,
        onSessionInvalidated: (@Sendable (String?) async -> Void)? = nil
    ) {
        self.authAPI = authAPI
        self.keychainService = keychainService
        self.sessionService = sessionService
        self.onSessionInvalidated = onSessionInvalidated
    }

    /// Сбрасывает текущий refresh и увеличивает эпоху сессии (вызывать при logout / новом входе).
    func resetSession() {
        sessionEpoch &+= 1
        refreshTask?.cancel()
        refreshTask = nil
    }

    func getValidToken() async throws -> String? {
        if let task = refreshTask {
            return try await task.value
        }
        return try await keychainService.getToken(for: .accessToken)
    }

    func refreshTokenIfNeeded(failedToken: String?) async throws -> String {
        if let task = refreshTask {
            return try await task.value
        }

        if let failedToken,
           let currentToken = try await keychainService.getToken(for: .accessToken),
           currentToken != failedToken {
            return currentToken
        }

        return try await refreshToken()
    }

    func refreshToken() async throws -> String {
        if let task = refreshTask {
            return try await task.value
        }

        let capturedEpoch = sessionEpoch

        let task = Task<String, Error> {
            guard let refreshToken = try await keychainService.getToken(for: .refreshToken) else {
                await invalidateSessionIfCurrent(epoch: capturedEpoch)
                throw AppError.unauthorized(message: nil)
            }

            do {
                let request = RefreshRequest(refresh: refreshToken)
                let response = try await authAPI.refresh(request)

                try await commitRefreshedTokens(
                    access: response.access,
                    refresh: response.refresh,
                    epoch: capturedEpoch
                )

                return response.access
            } catch {
                if shouldInvalidateSession(error) {
                    await invalidateSessionIfCurrent(epoch: capturedEpoch)
                }
                throw error
            }
        }

        refreshTask = task
        defer {
            if refreshTask == task {
                refreshTask = nil
            }
        }
        return try await task.value
    }

    private func commitRefreshedTokens(
        access: String,
        refresh: String,
        epoch: UInt64
    ) async throws {
        guard epoch == sessionEpoch, !Task.isCancelled else {
            throw AppError.cancelled
        }

        try await keychainService.save(token: access, for: .accessToken)

        guard epoch == sessionEpoch, !Task.isCancelled else {
            throw AppError.cancelled
        }

        try await keychainService.save(token: refresh, for: .refreshToken)
    }

    private func invalidateSessionIfCurrent(epoch: UInt64) async {
        guard epoch == sessionEpoch else { return }

        sessionEpoch &+= 1
        refreshTask = nil

        let currentUserUUID = await sessionService.currentUserUUID
        do {
            try await keychainService.deleteToken(for: .accessToken)
        } catch {
            logger.error("Failed to delete access token on session invalidation: \(String(describing: error), privacy: .public)")
        }
        do {
            try await keychainService.deleteToken(for: .refreshToken)
        } catch {
            logger.error("Failed to delete refresh token on session invalidation: \(String(describing: error), privacy: .public)")
        }
        await onSessionInvalidated?(currentUserUUID)
        await sessionService.clear()
    }

    private func shouldInvalidateSession(_ error: Error) -> Bool {
        switch AppError.from(error) {
        case .unauthorized, .forbidden:
            return true
        default:
            return false
        }
    }
}
