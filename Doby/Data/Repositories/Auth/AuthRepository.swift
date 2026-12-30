import Foundation
import os

final class AuthRepository: AuthRepositoryProtocol {
    private let api: AuthAPIProtocol
    private let storage: UserStorage
    private let petStorage: PetStorage
    private let session: SessionService
    private let keychain: any KeychainServiceProtocol
    private let tokenManager: TokenManager
    private let clearLocalSession: (@Sendable () async -> Void)?
    private let logService = LogService.shared

    init(
        api: AuthAPIProtocol,
        storage: UserStorage,
        petStorage: PetStorage,
        session: SessionService,
        keychain: any KeychainServiceProtocol,
        tokenManager: TokenManager,
        clearLocalSession: (@Sendable () async -> Void)? = nil
    ) {
        self.api = api
        self.storage = storage
        self.petStorage = petStorage
        self.session = session
        self.keychain = keychain
        self.tokenManager = tokenManager
        self.clearLocalSession = clearLocalSession
    }

    func register(input: RegisterInput) async throws {
        let request = RegisterRequestMapper.map(input: input)
        let response = try await api.register(request)
        let user = UserMapper.mapToDomain(from: response.user)

        await tokenManager.resetSession()
        try await saveTokens(
            accessToken: response.access_token,
            refreshToken: response.refresh_token
        )

        do {
            try await storage.save(user)
        } catch {
            await deleteTokens()
            throw error
        }

        startStorages(for: user.uuid)
        session.start(userUUID: user.uuid)
    }

    func login(input: LoginInput) async throws {
        let request = LoginRequestMapper.map(input: input)
        let response = try await api.login(request)
        let user = UserMapper.mapToDomain(from: response.user)

        await tokenManager.resetSession()
        try await saveTokens(
            accessToken: response.access_token,
            refreshToken: response.refresh_token
        )

        do {
            try await storage.save(user)
        } catch {
            await deleteTokens()
            throw error
        }

        startStorages(for: user.uuid)
        session.start(userUUID: user.uuid)
    }

    func logout() async throws {
        let currentUserUUID = session.currentUserUUID

        do {
            try await api.logout()
        } catch {
            logService.auth.error("Server logout failed, clearing local session anyway: \(error.localizedDescription)")
        }

        await tokenManager.resetSession()
        await deleteTokens()
        await clearLocalStorages(userUUID: currentUserUUID)
        session.clear()
    }

    func refresh(input: RefreshInput) async throws {
        let request = RefreshRequestMapper.map(input: input)
        let response = try await api.refresh(request)

        try await saveTokens(accessToken: response.access, refreshToken: response.refresh)
    }

    private func saveTokens(accessToken: String, refreshToken: String) async throws {
        do {
            try await keychain.save(token: accessToken, for: .accessToken)
            try await keychain.save(token: refreshToken, for: .refreshToken)
        } catch {
            await deleteTokens()
            throw error
        }
    }

    private func deleteTokens() async {
        do {
            try await keychain.deleteToken(for: .accessToken)
        } catch {
            logService.auth.error("Failed to delete access token: \(String(describing: error), privacy: .public)")
        }

        do {
            try await keychain.deleteToken(for: .refreshToken)
        } catch {
            logService.auth.error("Failed to delete refresh token: \(String(describing: error), privacy: .public)")
        }
    }

    private func startStorages(for uuid: String) {
        storage.start(userUUID: uuid)
        petStorage.start(ownerUUID: uuid)
    }

    private func clearLocalStorages(userUUID: String?) async {
        if let clearLocalSession {
            await clearLocalSession()
            return
        }

        do {
            try await petStorage.clear(ownerUUID: userUUID)
        } catch {
            logService.database.error("Failed to clear pet storage on logout: \(error.localizedDescription)")
        }
        petStorage.stop()

        do {
            try await storage.clear(userUUID: userUUID)
        } catch {
            logService.database.error("Failed to clear user storage on logout: \(error.localizedDescription)")
            storage.stop()
        }
    }
}
