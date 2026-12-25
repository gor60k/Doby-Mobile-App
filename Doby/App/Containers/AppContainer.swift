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
    let sessionService = SessionService()
    let tokenManager: TokenManager
    
    // MARK: - API
    let apiClient: APIClient
    let authApiClient: APIClient
    
    // MARK: - Репозитории
    let authRepository: AuthRepositoryProtocol
    let userRepository: UserRepositoryProtocol
    let petRepository: PetRepositoryProtocol
    
    init() throws {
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
            keychain: keychainService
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
