import Alamofire
import Foundation
import GRDB
import Observation

@MainActor
@Observable
final class AppContainer {
    let dbPool: DatabasePool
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
    
    init() throws {
        self.sessionService = SessionService()
        authApiClient = AppContainer.makePlainClient()
        
        let dbURL = try Self.makeDatabaseURL()
        
        dbPool = try DatabasePool(path: dbURL.path)
        
        let migrator = MigrationsManager.makeMigrator()
        try migrator.migrate(dbPool)
        
        userStorageActor = UserStorageActor(dbPool: dbPool)
        let userStorage = UserStorage(actor: userStorageActor)
        self.userStorage = userStorage
        
        petStorageActor = PetStorageActor(dbPool: dbPool)
        let petStorage = PetStorage(actor: petStorageActor)
        self.petStorage = petStorage

        cityStorageActor = CityStorageActor(dbPool: dbPool)
        let cityStorage = CityStorage(actor: cityStorageActor)
        self.cityStorage = cityStorage
        
        tokenManager = TokenManager(
            authAPI: AuthAPI(apiClient: authApiClient),
            keychainService: keychainService,
            sessionService: sessionService,
            onSessionInvalidated: { userUUID in
                try? await petStorage.clear(ownerUUID: userUUID)
                await petStorage.stop()
                try? await userStorage.clear(userUUID: userUUID)
                await userStorage.stop()
            }
        )
        
        apiClient = AppContainer.makeAuthorizedClient(tokenManager: tokenManager)
        
        authRepository = AuthRepository(
            api: AuthAPI(apiClient: apiClient),
            storage: userStorage,
            petStorage: petStorage,
            session: sessionService,
            keychain: keychainService,
            tokenManager: tokenManager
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
    }

    // MARK: - Preview

    private init(
        previewDBPool: DatabasePool,
        sessionService: SessionService,
        authRepository: AuthRepositoryProtocol,
        userRepository: UserRepositoryProtocol,
        petRepository: PetRepositoryProtocol
    ) {
        self.sessionService = sessionService
        self.authApiClient = AppContainer.makePlainClient()
        self.dbPool = previewDBPool

        self.userStorageActor = UserStorageActor(dbPool: previewDBPool)
        let userStorage = UserStorage(actor: userStorageActor)
        self.userStorage = userStorage

        self.petStorageActor = PetStorageActor(dbPool: previewDBPool)
        let petStorage = PetStorage(actor: petStorageActor)
        self.petStorage = petStorage

        self.cityStorageActor = CityStorageActor(dbPool: previewDBPool)
        let cityStorage = CityStorage(actor: cityStorageActor)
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
            previewDBPool: sharedPreviewDBPool,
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

    private static let sharedPreviewDBPool: DatabasePool = {
        do {
            let dir = FileManager.default.temporaryDirectory
                .appendingPathComponent("doby-previews", isDirectory: true)
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let dbURL = dir.appendingPathComponent("preview-\(ProcessInfo.processInfo.processIdentifier).sqlite")
            let pool = try DatabasePool(path: dbURL.path)
            try MigrationsManager.makeMigrator().migrate(pool)
            return pool
        } catch {
            preconditionFailure("Failed to create preview DatabasePool: \(error)")
        }
    }()
}

private extension AppContainer {
    static func makePlainClient() -> APIClient {
        let session = Session(eventMonitors: [NetworkLogService()])
        
        return APIClient(session: session)
    }
    
    static func makeAuthorizedClient(tokenManager: TokenManager) -> APIClient {
        let interceptor = AuthInterceptor(tokenManager: tokenManager)
        
        let session = Session(
            interceptor: interceptor,
            eventMonitors: [NetworkLogService()]
        )
        
        return APIClient(session: session)
    }
    
    static func makeDatabaseURL() throws -> URL {
        let appSupport = try FileManager.default
            .url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
        
        let directory = appSupport
            .appendingPathComponent("Database", isDirectory: true)
        
        try FileManager.default
            .createDirectory(
                at: directory,
                withIntermediateDirectories: true
            )
        
        return directory.appendingPathComponent("app.sqlite")
    }
}
