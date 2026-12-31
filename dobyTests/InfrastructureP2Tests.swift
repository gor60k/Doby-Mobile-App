import Foundation
import SwiftUI
import Testing
@testable import Doby

@Suite("DeepLinkManager Validation")
struct DeepLinkValidationTests {
    @Test func parsesCaseInsensitiveSchemeHostAndTrailingSlash() throws {
        let validCases: [(String, String)] = [
            ("dobydog://profile/user-uuid-123", "user-uuid-123"),
            ("DOBYDOG://Profile/user_ABC-42/", "user_ABC-42"),
            ("dobydog://profile/550e8400-e29b-41d4-a716-446655440000", "550e8400-e29b-41d4-a716-446655440000")
        ]

        for (rawURL, expectedUUID) in validCases {
            let url = try #require(URL(string: rawURL))
            #expect(DeepLinkManager.parse(url: url) == .profile(expectedUUID), "Expected valid URL: \(rawURL)")
        }
    }

    @Test func rejectsPathTraversalExtraSegmentsAndInvalidCharacters() throws {
        let tooLongUUID = String(repeating: "a", count: 129)
        let invalidCases = [
            "dobydog://profile/../../secret",
            "dobydog://profile/..",
            "dobydog://profile/%2e%2e",
            "dobydog://profile/user-1/extra",
            "dobydog://profile//user-1",
            "dobydog://profile/user-1//",
            "dobydog://profile/user%201",
            "dobydog://profile/user.1",
            "dobydog://profile/\(tooLongUUID)",
            "dobydog://profile/",
            "https://profile/user-uuid-123"
        ]

        for rawURL in invalidCases {
            let url = try #require(URL(string: rawURL))
            #expect(DeepLinkManager.parse(url: url) == nil, "Expected rejected URL: \(rawURL)")
        }
    }
}

@Suite("CityStorage & UserRepository Cities TTL")
struct CityStorageTTLTests {
    @MainActor
    private final class StubUserAPI: UserAPIProtocol {
        var citiesHandler: (@Sendable () async throws -> [CityDTO])?
        private(set) var getCitiesCallCount = 0

        func getMe() async throws -> UserDTO {
            throw AppError.unknown(message: "Not implemented in test")
        }

        func getUser(with userUUID: String) async throws -> UserDTO {
            throw AppError.unknown(message: "Not implemented in test")
        }

        func updateMe(_ request: UpdateUserRequest) async throws -> UserDTO {
            throw AppError.unknown(message: "Not implemented in test")
        }

        func getCities() async throws -> [CityDTO] {
            getCitiesCallCount += 1
            guard let citiesHandler else {
                throw AppError.unknown(message: "Missing citiesHandler")
            }
            return try await citiesHandler()
        }

        func uploadPhoto(_ request: PhotoRequest) async throws -> PhotoDTO {
            throw AppError.unknown(message: "Not implemented in test")
        }

        func deletePhoto(photoId: Int) async throws -> EmptyDTO {
            throw AppError.unknown(message: "Not implemented in test")
        }
    }

    @MainActor
    @Test func sortsOnSaveDeduplicatesLoadAndClearsCache() async throws {
        let dbWriter = try DatabaseManager.makeInMemoryDatabase()
        let actor = CityStorageActor(dbWriter: dbWriter)
        let suiteName = "doby.tests.city.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let storage = CityStorage(actor: actor, defaults: defaults)
        #expect(storage.isCacheExpired)

        try await storage.save([
            City(id: 2, name: "Ярославль", translit: "yaroslavl"),
            City(id: 1, name: "Архангельск", translit: "arkhangelsk"),
            City(id: 3, name: "Москва", translit: "moscow")
        ])

        #expect(storage.cities?.map(\.name) == ["Архангельск", "Москва", "Ярославль"])
        #expect(!storage.isCacheExpired)

        let freshStorage = CityStorage(actor: actor, defaults: defaults)
        #expect(!freshStorage.isCacheExpired)

        async let firstLoad: Void = freshStorage.load()
        async let secondLoad: Void = freshStorage.load()
        _ = await (firstLoad, secondLoad)

        #expect(freshStorage.cities?.map(\.name) == ["Архангельск", "Москва", "Ярославль"])

        try await freshStorage.clear()
        #expect(freshStorage.cities == nil)
        #expect(freshStorage.isCacheExpired)
        #expect(await freshStorage.cachedCities() == nil)
    }

    @MainActor
    @Test func respectsTTLAndFallsBackToCachedCitiesOnNetworkFailure() async throws {
        let dbWriter = try DatabaseManager.makeInMemoryDatabase()
        let suiteName = "doby.tests.city.ttl.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        var currentTime = Date(timeIntervalSince1970: 1_700_000_000)
        let cityStorage = CityStorage(
            actor: CityStorageActor(dbWriter: dbWriter),
            defaults: defaults,
            ttl: 60 * 60 * 24,
            now: { currentTime }
        )
        let userStorage = UserStorage(actor: UserStorageActor(dbWriter: dbWriter))
        let petStorage = PetStorage(actor: PetStorageActor(dbWriter: dbWriter))
        let session = SessionService(defaults: nil)
        let api = StubUserAPI()
        let repository = UserRepository(
            api: api,
            userStorage: userStorage,
            petStorage: petStorage,
            cityStorage: cityStorage,
            session: session
        )

        // 1. Первичная загрузка идёт в сеть и кэширует результат в отсортированном порядке.
        api.citiesHandler = {
            [
                CityDTO(id: 2, name: "Москва", translit: "moscow"),
                CityDTO(id: 1, name: "Казань", translit: "kazan")
            ]
        }
        let initial = try await repository.getCities()
        #expect(initial.map(\.name) == ["Казань", "Москва"])
        #expect(api.getCitiesCallCount == 1)

        // 2. Пока TTL не истёк, повторный вызов отдаёт кэш без сетевого запроса.
        currentTime.addTimeInterval(60 * 60)
        let fromCache = try await repository.getCities()
        #expect(fromCache.map(\.name) == ["Казань", "Москва"])
        #expect(api.getCitiesCallCount == 1)

        // 3. После истечения 24ч вызывается сеть и кэш обновляется.
        currentTime.addTimeInterval(60 * 60 * 24)
        api.citiesHandler = {
            [
                CityDTO(id: 3, name: "Сочи", translit: "sochi"),
                CityDTO(id: 1, name: "Казань", translit: "kazan")
            ]
        }
        let refreshed = try await repository.getCities()
        #expect(refreshed.map(\.name) == ["Казань", "Сочи"])
        #expect(api.getCitiesCallCount == 2)

        // 4. При следующем истечении TTL и падении сети возвращается локальный кэш.
        currentTime.addTimeInterval(60 * 60 * 25)
        api.citiesHandler = {
            throw AppError.noInternet
        }
        let fallback = try await repository.getCities()
        #expect(fallback.map(\.name) == ["Казань", "Сочи"])
        #expect(api.getCitiesCallCount == 3)

        // 5. Отмена задачи должна пробрасываться наверх без fallback на устаревший кэш.
        api.citiesHandler = {
            throw CancellationError()
        }
        await #expect(throws: CancellationError.self) {
            _ = try await repository.getCities()
        }

        api.citiesHandler = {
            throw AppError.cancelled
        }
        await #expect(throws: AppError.cancelled) {
            _ = try await repository.getCities()
        }
    }

    @MainActor
    @Test func saveCancelsInFlightLoadAndPreservesFreshCities() async throws {
        let dbWriter = try DatabaseManager.makeInMemoryDatabase()
        let actor = CityStorageActor(dbWriter: dbWriter)
        let suiteName = "doby.tests.city.savecancel.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        try await actor.replaceAll([
            CityRecord(id: 1, name: "Старый", translit: "old")
        ])

        let storage = CityStorage(actor: actor, defaults: defaults)
        let loadTask = Task {
            await storage.load()
        }
        try await storage.save([
            City(id: 2, name: "Новый", translit: "new")
        ])
        await loadTask.value

        #expect(storage.cities?.map(\.name) == ["Новый"])
    }
}

@Suite("APIClient & AuthAPI Routing")
struct APIClientAndAuthAPITests {
    private struct DateEnvelope: Decodable, Sendable {
        let dt_created: Date
    }

    private actor RecordingAPIClient: APIClientProtocol {
        private(set) var requestedPaths: [String] = []

        func request<E: APIEndpointProtocol>(_ endpoint: E) async throws -> E.Response {
            requestedPaths.append(endpoint.path)
            if let empty = EmptyDTO() as? E.Response {
                return empty
            }
            if let refresh = RefreshResponse(access: "a", refresh: "r") as? E.Response {
                return refresh
            }
            let sampleUser = UserDTO(
                uuid: "u-1",
                username: "alice",
                first_name: nil,
                last_name: nil,
                patronymic: nil,
                avatar: nil,
                phone: nil,
                city: nil,
                bio: nil,
                pets: nil,
                photos: nil
            )
            if let login = LoginResponse(user: sampleUser, access_token: "a", refresh_token: "r") as? E.Response {
                return login
            }
            if let register = RegisterResponse(user: sampleUser, access_token: "a", refresh_token: "r") as? E.Response {
                return register
            }
            throw AppError.invalidResponse
        }
    }

    @Test func decodesISO8601WithFractionalStandardAndTimezoneOffset() throws {
        let decoder = APIClient.makeDecoder()
        let samples = [
            #"{"dt_created": "2026-12-26T02:00:00.123456Z"}"#,
            #"{"dt_created": "2026-12-26T02:00:00Z"}"#,
            #"{"dt_created": "2026-12-26T05:00:00+03:00"}"#,
            #"{"dt_created": "2026-12-26T05:00:00.123+03:00"}"#
        ]

        for sample in samples {
            let decoded = try decoder.decode(DateEnvelope.self, from: Data(sample.utf8))
            #expect(decoded.dt_created.timeIntervalSince1970 > 0)
        }
    }

    @MainActor
    @Test func routesPublicAndAuthorizedEndpointsToSeparateClients() async throws {
        let publicClient = RecordingAPIClient()
        let authorizedClient = RecordingAPIClient()
        let authAPI = AuthAPI(publicClient: publicClient, authorizedClient: authorizedClient)

        _ = try await authAPI.login(LoginRequest(username: "alice", password: "secret"))
        _ = try await authAPI.register(RegisterRequest(username: "alice", password: "secret"))
        _ = try await authAPI.refresh(RefreshRequest(refresh: "r-1"))
        try await authAPI.logout()
        try await authAPI.delete()

        #expect(await publicClient.requestedPaths == ["/auth/login/", "/auth/register/", "/auth/token/refresh/"])
        #expect(await authorizedClient.requestedPaths == ["/auth/logout/", "/auth/delete/me/"])
    }
}

@Suite("ThemeService & PrimaryColorService")
struct AppearanceServicesTests {
    @MainActor
    @Test func persistsAndRestoresThemeAndPrimaryColor() throws {
        let suiteName = "doby.tests.appearance.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let themeService = ThemeService(defaults: defaults)
        #expect(themeService.theme == .system)
        #expect(themeService.colorScheme == nil)

        themeService.setTheme(.dark)
        #expect(themeService.theme == .dark)
        #expect(themeService.colorScheme == .dark)

        let restoredTheme = ThemeService(defaults: defaults)
        #expect(restoredTheme.theme == .dark)

        let colorService = PrimaryColorService(defaults: defaults)
        #expect(colorService.primaryColor == .yellow)

        colorService.setPrimaryColor(.blue)
        #expect(colorService.primaryColor == .blue)

        let restoredColor = PrimaryColorService(defaults: defaults)
        #expect(restoredColor.primaryColor == .blue)

        defaults.set("invalid-value", forKey: "theme")
        defaults.set("invalid-color", forKey: "primaryColor")
        #expect(ThemeService(defaults: defaults).theme == .system)
        #expect(PrimaryColorService(defaults: defaults).primaryColor == .yellow)
    }
}
