import Alamofire
import Foundation
import GRDB
import Observation
import os

@MainActor
@Observable
final class AppContainer {
    let dbWriter: any DatabaseWriter
    let userStorageActor: UserStorageActor
    let petStorageActor: PetStorageActor
    let cityStorageActor: CityStorageActor

    // MARK: - Хранилища
    let userStorage: UserStorage
    let petStorage: PetStorage
    let cityStorage: CityStorage

    // MARK: - Сервисы инфраструктуры
    let keychainService = KeychainService()
    let sessionService: SessionService
    let tokenManager: TokenManager

    // MARK: - API
    let apiClient: APIClient
    let authApiClient: APIClient

    // MARK: - Репозитории
    let authRepository: AuthRepositoryProtocol
    let userRepository: UserRepositoryProtocol
    let petRepository: PetRepositoryProtocol

    init() {
        let sessionService = SessionService()
        self.sessionService = sessionService
        authApiClient = AppContainer.makePlainClient()

        let dbWriter = DatabaseManager.makeDatabase()
        self.dbWriter = dbWriter

        userStorageActor = UserStorageActor(dbWriter: dbWriter)
        let userStorage = UserStorage(actor: userStorageActor)
        self.userStorage = userStorage

        petStorageActor = PetStorageActor(dbWriter: dbWriter)
        let petStorage = PetStorage(actor: petStorageActor)
        self.petStorage = petStorage

        cityStorageActor = CityStorageActor(dbWriter: dbWriter)
        let cityStorage = CityStorage(actor: cityStorageActor)
        self.cityStorage = cityStorage

        let clearLocalSession: @Sendable () async -> Void = {
            await MainActor.run {
                petStorage.stop()
                userStorage.stop()
            }
            do {
                try await DatabaseManager.clearUserData(in: dbWriter)
            } catch {
                LogService.shared.database.error(
                    "Failed to clear local user data: \(error.localizedDescription, privacy: .public)"
                )
            }
        }

        let tokenManager = TokenManager(
            authAPI: AuthAPI(apiClient: authApiClient),
            keychainService: keychainService,
            sessionService: sessionService,
            onSessionInvalidated: { _ in
                await clearLocalSession()
            }
        )
        self.tokenManager = tokenManager

        apiClient = AppContainer.makeAuthorizedClient(tokenManager: tokenManager)

        authRepository = AuthRepository(
            api: AuthAPI(
                publicClient: authApiClient,
                authorizedClient: apiClient
            ),
            storage: userStorage,
            petStorage: petStorage,
            session: sessionService,
            keychain: keychainService,
            tokenManager: tokenManager,
            clearLocalSession: clearLocalSession
        )

        userRepository = UserRepository(
            api: UserAPI(apiClient: apiClient),
            userStorage: userStorage,
            petStorage: petStorage,
            cityStorage: cityStorage,
            session: sessionService
        )

        petRepository = PetRepository(
            api: PetAPI(apiClient: apiClient),
            storage: petStorage,
            session: sessionService
        )

        if sessionService.isAuthenticated, let userUUID = sessionService.currentUserUUID {
            userStorage.start(userUUID: userUUID)
            petStorage.start(ownerUUID: userUUID)
        }

        let keychainService = self.keychainService
        Task {
            await sessionService.reconcileWithKeychain(keychainService) {
                await tokenManager.resetSession()
                await clearLocalSession()
            }
        }
    }

    // MARK: - Preview

    private init(
        previewDBWriter: any DatabaseWriter,
        sessionService: SessionService,
        authRepository: AuthRepositoryProtocol,
        userRepository: UserRepositoryProtocol,
        petRepository: PetRepositoryProtocol
    ) {
        self.sessionService = sessionService
        self.authApiClient = AppContainer.makePlainClient()
        self.dbWriter = previewDBWriter

        self.userStorageActor = UserStorageActor(dbWriter: previewDBWriter)
        let userStorage = UserStorage(actor: userStorageActor)
        self.userStorage = userStorage

        self.petStorageActor = PetStorageActor(dbWriter: previewDBWriter)
        let petStorage = PetStorage(actor: petStorageActor)
        self.petStorage = petStorage

        self.cityStorageActor = CityStorageActor(dbWriter: previewDBWriter)
        let cityStorage = CityStorage(actor: cityStorageActor, defaults: nil)
        self.cityStorage = cityStorage

        self.tokenManager = TokenManager(
            authAPI: AuthAPI(apiClient: authApiClient),
            keychainService: keychainService,
            sessionService: sessionService,
            onSessionInvalidated: { _ in }
        )

        self.apiClient = AppContainer.makeAuthorizedClient(tokenManager: tokenManager)
        self.authRepository = authRepository
        self.userRepository = userRepository
        self.petRepository = petRepository
    }

    static func makePreview(
        authRepository: AuthRepositoryProtocol? = nil,
        userRepository: UserRepositoryProtocol? = nil,
        petRepository: PetRepositoryProtocol? = nil,
        isRegistered: Bool = true,
        isAuthenticated: Bool = true,
        currentUserUUID: String? = "preview-user-current"
    ) -> AppContainer {
        AppContainer(
            previewDBWriter: sharedPreviewDBWriter,
            sessionService: SessionService(
                isRegistered: isRegistered,
                isAuthenticated: isAuthenticated,
                currentUserUUID: currentUserUUID,
                defaults: nil
            ),
            authRepository: authRepository ?? MockAuthRepository(),
            userRepository: userRepository ?? MockUserRepository(),
            petRepository: petRepository ?? MockPetRepository()
        )
    }

    private static let sharedPreviewDBWriter: any DatabaseWriter = {
        do {
            return try DatabaseManager.makeInMemoryDatabase()
        } catch {
            preconditionFailure("Failed to create preview DatabaseQueue: \(error)")
        }
    }()
}

private extension AppContainer {
    static func makeSessionConfiguration() -> URLSessionConfiguration {
        let configuration = URLSessionConfiguration.af.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 120
        return configuration
    }

    static func makePlainClient() -> APIClient {
        let session = Session(
            configuration: makeSessionConfiguration(),
            eventMonitors: [NetworkLogService()]
        )

        return APIClient(session: session)
    }

    static func makeAuthorizedClient(tokenManager: TokenManager) -> APIClient {
        let interceptor = AuthInterceptor(tokenManager: tokenManager)

        let session = Session(
            configuration: makeSessionConfiguration(),
            interceptor: interceptor,
            eventMonitors: [NetworkLogService()]
        )

        return APIClient(session: session)
    }
}
