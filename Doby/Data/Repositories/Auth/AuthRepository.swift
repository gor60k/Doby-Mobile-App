import Foundation
import os

final class AuthRepository: AuthRepositoryProtocol {
    private let api: AuthAPIProtocol
    private let storage: UserStorage
    private let petStorage: PetStorage
    private let session: SessionService
    private let keychain: KeychainService
    private let logService = LogService.shared

    init(
        api: AuthAPIProtocol,
        storage: UserStorage,
        petStorage: PetStorage,
        session: SessionService,
        keychain: KeychainService
    ) {
        self.api = api
        self.storage = storage
        self.petStorage = petStorage
        self.session = session
        self.keychain = keychain
    }

    func register(input: RegisterInput) async throws {
        let request = RegisterRequestMapper.map(input: input)
        let response = try await api.register(request)
        let user = UserMapper.mapToDomain(from: response.user)

        await saveTokens(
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

        await saveTokens(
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

        await deleteTokens()
        await clearLocalStorages(userUUID: currentUserUUID)
        session.clear()
    }

    func refresh(input: RefreshInput) async throws {
        let request = RefreshRequestMapper.map(input: input)
        let response = try await api.refresh(request)

        await saveTokens(accessToken: response.access, refreshToken: response.refresh)
    }

    private func saveTokens(accessToken: String, refreshToken: String) async {
        await keychain.deleteToken(for: .accessToken)
        await keychain.deleteToken(for: .refreshToken)
        await keychain.save(token: accessToken, for: .accessToken)
        await keychain.save(token: refreshToken, for: .refreshToken)
    }

    private func deleteTokens() async {
        await keychain.deleteToken(for: .accessToken)
        await keychain.deleteToken(for: .refreshToken)
    }

    private func startStorages(for uuid: String) {
        storage.start(userUUID: uuid)
        petStorage.start(ownerUUID: uuid)
    }

    private func clearLocalStorages(userUUID: String?) async {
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
