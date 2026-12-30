import Foundation
import Observation
import os

@MainActor
@Observable
final class SessionService {
    private let defaults: UserDefaults?
    private let authStorageKey = "isAuthenticated"
    private let regStorageKey = "isRegistered"
    private let currentUserUUIDKey = "isCurrentUserUUID"
    private var stateVersion: UInt64 = 0

    private(set) var currentUserUUID: String?
    private(set) var isRegistered: Bool
    private(set) var isAuthenticated: Bool

    init() {
        let defaults = UserDefaults.standard
        self.defaults = defaults
        self.isRegistered = defaults.bool(forKey: regStorageKey)
        self.isAuthenticated = defaults.bool(forKey: authStorageKey)
        self.currentUserUUID = defaults.string(forKey: currentUserUUIDKey)
    }

    init(
        isRegistered: Bool = true,
        isAuthenticated: Bool = true,
        currentUserUUID: String? = nil,
        defaults: UserDefaults? = nil
    ) {
        self.defaults = defaults
        self.isRegistered = isRegistered
        self.isAuthenticated = isAuthenticated
        self.currentUserUUID = currentUserUUID
    }

    func start(userUUID: String) {
        currentUserUUID = userUUID
        isRegistered = true
        isAuthenticated = true
        persist()
    }

    func clear() {
        currentUserUUID = nil
        isAuthenticated = false
        persist()
    }

    func setAuthenticated(_ value: Bool) {
        guard isAuthenticated != value else { return }
        isAuthenticated = value
        persist()
    }

    func setRegistered(_ value: Bool) {
        guard isRegistered != value else { return }
        isRegistered = value
        persist()
    }

    /// Сверка состояния сессии с Keychain на старте приложения:
    /// - при чистой установке (`!isAuthenticated`) удаляет осиротевшие токены;
    /// - при восстановлении из бэкапа (`isAuthenticated`, но токенов нет) сбрасывает сессию;
    /// - при системной ошибке Keychain сессию не трогает.
    func reconcileWithKeychain(
        _ keychain: any KeychainServiceProtocol,
        onMissingTokens: @escaping @Sendable () async -> Void
    ) async {
        let logger = LogService.shared.auth
        let initiallyAuthenticated = isAuthenticated
        let initialVersion = stateVersion

        let accessToken: String?
        let refreshToken: String?
        do {
            accessToken = try await keychain.getToken(for: .accessToken)
            refreshToken = try await keychain.getToken(for: .refreshToken)
        } catch {
            logger.error(
                "Skipped session reconciliation due to Keychain error: \(String(describing: error), privacy: .public)"
            )
            return
        }

        guard stateVersion == initialVersion else {
            return
        }

        if !initiallyAuthenticated {
            if accessToken != nil || refreshToken != nil {
                logger.info("Clearing orphaned Keychain tokens for unauthenticated session")
                do {
                    try await keychain.deleteToken(for: .accessToken)
                } catch {
                    logger.error(
                        "Failed to delete orphaned access token: \(String(describing: error), privacy: .public)"
                    )
                }

                guard stateVersion == initialVersion else {
                    return
                }

                do {
                    try await keychain.deleteToken(for: .refreshToken)
                } catch {
                    logger.error(
                        "Failed to delete orphaned refresh token: \(String(describing: error), privacy: .public)"
                    )
                }
            }
            return
        }

        if accessToken == nil && refreshToken == nil {
            logger.warning("Authenticated session has no tokens in Keychain; clearing local session")
            await onMissingTokens()

            guard stateVersion == initialVersion else {
                return
            }

            clear()
        }
    }

    private func persist() {
        stateVersion &+= 1
        defaults?.set(isRegistered, forKey: regStorageKey)
        defaults?.set(isAuthenticated, forKey: authStorageKey)
        if let currentUserUUID {
            defaults?.set(currentUserUUID, forKey: currentUserUUIDKey)
        } else {
            defaults?.removeObject(forKey: currentUserUUIDKey)
        }
    }
}
