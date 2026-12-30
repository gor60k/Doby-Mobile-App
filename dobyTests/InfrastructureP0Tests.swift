import Alamofire
import Foundation
import GRDB
import Security
import Testing
@testable import Doby

@Suite("APIPathPolicy & NetworkLogService")
struct NetworkSecurityTests {
    @Test func normalizesAndDetectsSensitiveAuthPaths() {
        let sensitivePaths = [
            "/api/auth/login/",
            "/api/auth/register/",
            "/api/auth/token/refresh/",
            "/api/auth/logout/",
            "/API/Auth/Login",
            "/auth/login",
            "/auth/refresh",
            "/api/auth/password/reset/"
        ]

        for path in sensitivePaths {
            #expect(NetworkLogService.isSensitivePath(path), "Expected sensitive path: \(path)")
        }

        let regularPaths = [
            "/api/users/me/",
            "/api/pets/",
            "/api/cities/",
            "/api/auth-helper/",
            ""
        ]

        for path in regularPaths {
            #expect(!NetworkLogService.isSensitivePath(path), "Expected non-sensitive path: \(path)")
        }
    }

    @Test func classifiesPublicAndNonRetriableAuthPaths() throws {
        let loginURL = try #require(URL(string: "https://example.com/api/auth/login/"))
        let refreshURL = try #require(URL(string: "https://example.com/api/auth/token/refresh/"))
        let legacyRefreshURL = try #require(URL(string: "https://example.com/api/auth/refresh/"))
        let logoutURL = try #require(URL(string: "https://example.com/api/auth/logout/"))
        let profileURL = try #require(URL(string: "https://example.com/api/users/me/"))

        #expect(APIPathPolicy.isPublicAuthPath(loginURL))
        #expect(APIPathPolicy.isNonRetriableAuthPath(loginURL))

        #expect(APIPathPolicy.isPublicAuthPath(refreshURL))
        #expect(APIPathPolicy.isNonRetriableAuthPath(refreshURL))

        #expect(APIPathPolicy.isPublicAuthPath(legacyRefreshURL))
        #expect(APIPathPolicy.isNonRetriableAuthPath(legacyRefreshURL))

        #expect(!APIPathPolicy.isPublicAuthPath(logoutURL))
        #expect(APIPathPolicy.isNonRetriableAuthPath(logoutURL))

        #expect(!APIPathPolicy.isPublicAuthPath(profileURL))
        #expect(!APIPathPolicy.isNonRetriableAuthPath(profileURL))
    }

    @Test func sanitizesHeadersAndStripsURLQuery() throws {
        let sanitized = NetworkLogService.sanitizeHeaders([
            "Authorization": "Bearer super-secret",
            "Proxy-Authorization": "Basic abc",
            "Cookie": "session=123",
            "Set-Cookie": "session=456",
            "X-Api-Key": "secret-key",
            "Content-Type": "application/json"
        ])

        #expect(!sanitized.contains("super-secret"))
        #expect(!sanitized.contains("Basic abc"))
        #expect(!sanitized.contains("session=123"))
        #expect(!sanitized.contains("session=456"))
        #expect(!sanitized.contains("secret-key"))
        #expect(sanitized.contains("Authorization: <redacted>"))
        #expect(sanitized.contains("Content-Type: application/json"))

        let urlWithQuery = try #require(URL(string: "https://example.com/api/users/me/?token=secret#section"))
        #expect(NetworkLogService.sanitizedURLString(from: urlWithQuery) == "https://example.com/api/users/me/")
    }

    @Test func truncatesLargeBodyIncludingMultibyteUTF8AndHandlesBinary() {
        let smallJSON = Data(#"{"ok":true}"#.utf8)
        #expect(NetworkLogService.formatBody(smallJSON).contains("\"ok\""))

        let largeCyrillic = Data(String(repeating: "Привет", count: 500).utf8)
        let formatted = NetworkLogService.formatBody(largeCyrillic, maxBytes: 25)
        #expect(formatted.contains("<truncated, total \(largeCyrillic.count) bytes>"))
        #expect(!formatted.isEmpty)

        let binaryData = Data([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x80, 0x90])
        #expect(NetworkLogService.formatBody(binaryData, maxBytes: 4) == "<binary 8 bytes>")
    }
}

@Suite("TokenManager & Keychain")
struct TokenManagerTests {
    @MainActor
    private final class StubAuthAPI: AuthAPIProtocol {
        private let handler: @Sendable (RefreshRequest) async throws -> RefreshResponse
        private(set) var refreshCallCount = 0

        init(handler: @escaping @Sendable (RefreshRequest) async throws -> RefreshResponse) {
            self.handler = handler
        }

        func register(_ request: RegisterRequest) async throws -> RegisterResponse {
            throw AppError.unknown(message: "Not implemented in test")
        }

        func login(_ request: LoginRequest) async throws -> LoginResponse {
            throw AppError.unknown(message: "Not implemented in test")
        }

        func logout() async throws {}

        func delete() async throws {}

        func refresh(_ request: RefreshRequest) async throws -> RefreshResponse {
            refreshCallCount += 1
            return try await handler(request)
        }
    }

    private actor InvalidatedTracker {
        private(set) var invalidatedUUIDs: [String?] = []

        func record(_ uuid: String?) {
            invalidatedUUIDs.append(uuid)
        }
    }

    @MainActor
    private func makeSession(userUUID: String = "user-1") -> SessionService {
        SessionService(
            isRegistered: true,
            isAuthenticated: true,
            currentUserUUID: userUUID,
            defaults: nil
        )
    }

    @MainActor
    @Test func deduplicatesConcurrentRefreshes() async throws {
        let keychain = MockKeychainService(initialTokens: [
            .accessToken: "old-access",
            .refreshToken: "old-refresh"
        ])
        let session = makeSession()
        let authAPI = StubAuthAPI { _ in
            try await Task.sleep(for: .milliseconds(80))
            return RefreshResponse(access: "new-access", refresh: "new-refresh")
        }
        let manager = TokenManager(
            authAPI: authAPI,
            keychainService: keychain,
            sessionService: session
        )

        async let first = manager.refreshTokenIfNeeded(failedToken: "old-access")
        async let second = manager.refreshTokenIfNeeded(failedToken: "old-access")

        let (token1, token2) = try await (first, second)

        #expect(token1 == "new-access")
        #expect(token2 == "new-access")
        #expect(authAPI.refreshCallCount == 1)
        #expect(await keychain.token(for: .accessToken) == "new-access")
        #expect(await keychain.token(for: .refreshToken) == "new-refresh")
    }

    @MainActor
    @Test func returnsCurrentTokenWhenAlreadyRefreshed() async throws {
        let keychain = MockKeychainService(initialTokens: [
            .accessToken: "fresh-access",
            .refreshToken: "fresh-refresh"
        ])
        let session = makeSession()
        let authAPI = StubAuthAPI { _ in
            RefreshResponse(access: "should-not-happen", refresh: "should-not-happen")
        }
        let manager = TokenManager(
            authAPI: authAPI,
            keychainService: keychain,
            sessionService: session
        )

        let token = try await manager.refreshTokenIfNeeded(failedToken: "stale-access")

        #expect(token == "fresh-access")
        #expect(authAPI.refreshCallCount == 0)
    }

    @MainActor
    @Test func invalidatesSessionOn401And403() async {
        for statusError in [AppError.unauthorized(message: nil), AppError.forbidden(message: nil)] {
            let keychain = MockKeychainService(initialTokens: [
                .accessToken: "old-access",
                .refreshToken: "old-refresh"
            ])
            let session = makeSession(userUUID: "user-42")
            let tracker = InvalidatedTracker()
            let authAPI = StubAuthAPI { _ in
                throw statusError
            }
            let manager = TokenManager(
                authAPI: authAPI,
                keychainService: keychain,
                sessionService: session,
                onSessionInvalidated: { uuid in
                    await tracker.record(uuid)
                }
            )

            await #expect(throws: AppError.self) {
                _ = try await manager.refreshToken()
            }

            #expect(await keychain.token(for: .accessToken) == nil)
            #expect(await keychain.token(for: .refreshToken) == nil)
            #expect(await tracker.invalidatedUUIDs == ["user-42"])
            #expect(!session.isAuthenticated && session.currentUserUUID == nil)
        }
    }

    @MainActor
    @Test func doesNotInvalidateSessionOnTransientErrorsAnd400() async {
        let nonInvalidatingErrors: [AppError] = [
            .badRequest(message: "Bad"),
            .noInternet,
            .timeout,
            .server(message: "Internal")
        ]

        for error in nonInvalidatingErrors {
            let keychain = MockKeychainService(initialTokens: [
                .accessToken: "old-access",
                .refreshToken: "old-refresh"
            ])
            let session = makeSession(userUUID: "user-99")
            let tracker = InvalidatedTracker()
            let authAPI = StubAuthAPI { _ in
                throw error
            }
            let manager = TokenManager(
                authAPI: authAPI,
                keychainService: keychain,
                sessionService: session,
                onSessionInvalidated: { uuid in
                    await tracker.record(uuid)
                }
            )

            await #expect(throws: AppError.self) {
                _ = try await manager.refreshToken()
            }

            #expect(await keychain.token(for: .accessToken) == "old-access")
            #expect(await keychain.token(for: .refreshToken) == "old-refresh")
            #expect(await tracker.invalidatedUUIDs.isEmpty)
            #expect(session.isAuthenticated && session.currentUserUUID == "user-99")
        }
    }

    @MainActor
    @Test func doesNotInvalidateSessionOnKeychainSystemError() async {
        let keychain = MockKeychainService(initialTokens: [
            .accessToken: "old-access",
            .refreshToken: "old-refresh"
        ])
        await keychain.setErrors(getError: KeychainError.unexpectedStatus(errSecInteractionNotAllowed))

        let session = makeSession(userUUID: "user-locked")
        let tracker = InvalidatedTracker()
        let authAPI = StubAuthAPI { _ in
            RefreshResponse(access: "new-access", refresh: "new-refresh")
        }
        let manager = TokenManager(
            authAPI: authAPI,
            keychainService: keychain,
            sessionService: session,
            onSessionInvalidated: { uuid in
                await tracker.record(uuid)
            }
        )

        await #expect(throws: KeychainError.unexpectedStatus(errSecInteractionNotAllowed)) {
            _ = try await manager.refreshToken()
        }

        #expect(await tracker.invalidatedUUIDs.isEmpty)
        #expect(session.isAuthenticated && session.currentUserUUID == "user-locked")
        #expect(await keychain.token(for: .refreshToken) == "old-refresh")
    }

    @MainActor
    @Test func invalidatesSessionWhenRefreshTokenIsMissing() async {
        let keychain = MockKeychainService(initialTokens: [.accessToken: "orphan-access"])
        let session = makeSession(userUUID: "user-missing")
        let tracker = InvalidatedTracker()
        let authAPI = StubAuthAPI { _ in
            RefreshResponse(access: "unused", refresh: "unused")
        }
        let manager = TokenManager(
            authAPI: authAPI,
            keychainService: keychain,
            sessionService: session,
            onSessionInvalidated: { uuid in
                await tracker.record(uuid)
            }
        )

        await #expect(throws: AppError.unauthorized(message: nil)) {
            _ = try await manager.refreshToken()
        }

        #expect(authAPI.refreshCallCount == 0)
        #expect(await tracker.invalidatedUUIDs == ["user-missing"])
        #expect(await keychain.token(for: .accessToken) == nil)
        #expect(!session.isAuthenticated)
    }

    @MainActor
    @Test func doesNotPersistTokensWhenResetSessionOccursDuringRefresh() async {
        let keychain = MockKeychainService(initialTokens: [
            .accessToken: "old-access",
            .refreshToken: "old-refresh"
        ])
        let session = makeSession(userUUID: "user-logout")
        let authAPI = StubAuthAPI { _ in
            try? await Task.sleep(for: .milliseconds(80))
            return RefreshResponse(access: "stale-new-access", refresh: "stale-new-refresh")
        }
        let manager = TokenManager(
            authAPI: authAPI,
            keychainService: keychain,
            sessionService: session
        )

        let refreshOperation = Task {
            try await manager.refreshToken()
        }

        try? await Task.sleep(for: .milliseconds(20))
        await manager.resetSession()
        try? await keychain.deleteToken(for: .accessToken)
        try? await keychain.deleteToken(for: .refreshToken)

        let result = await refreshOperation.result
        if case .success = result {
            Issue.record("Expected refresh after resetSession() to fail")
        }

        #expect(await keychain.token(for: .accessToken) == nil)
        #expect(await keychain.token(for: .refreshToken) == nil)
    }

    @MainActor
    @Test func getValidTokenPropagatesRefreshFailureInsteadOfReturningNil() async {
        let keychain = MockKeychainService(initialTokens: [
            .accessToken: "old-access",
            .refreshToken: "old-refresh"
        ])
        let session = makeSession()
        let authAPI = StubAuthAPI { _ in
            try await Task.sleep(for: .milliseconds(60))
            throw AppError.noInternet
        }
        let manager = TokenManager(
            authAPI: authAPI,
            keychainService: keychain,
            sessionService: session
        )

        let refreshOperation = Task {
            try await manager.refreshToken()
        }

        try? await Task.sleep(for: .milliseconds(15))

        await #expect(throws: AppError.noInternet) {
            _ = try await manager.getValidToken()
        }

        _ = await refreshOperation.result
    }
}

@Suite("AuthInterceptor & AuthRepository")
struct AuthInterceptorAndRepositoryTests {
    @MainActor
    private final class StubAuthAPI: AuthAPIProtocol {
        var loginHandler: (@Sendable (LoginRequest) async throws -> LoginResponse)?
        var refreshHandler: (@Sendable (RefreshRequest) async throws -> RefreshResponse)?
        var logoutHandler: (@Sendable () async throws -> Void)?

        func register(_ request: RegisterRequest) async throws -> RegisterResponse {
            throw AppError.unknown(message: "Not implemented in test")
        }

        func login(_ request: LoginRequest) async throws -> LoginResponse {
            guard let loginHandler else {
                throw AppError.unknown(message: "Missing loginHandler")
            }
            return try await loginHandler(request)
        }

        func logout() async throws {
            try await logoutHandler?()
        }

        func delete() async throws {}

        func refresh(_ request: RefreshRequest) async throws -> RefreshResponse {
            guard let refreshHandler else {
                throw AppError.unknown(message: "Missing refreshHandler")
            }
            return try await refreshHandler(request)
        }
    }

    private func makeTestDatabase() throws -> (DatabasePool, URL) {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("doby-p0-tests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let dbURL = dir.appendingPathComponent("test.sqlite")
        let dbPool = try DatabasePool(path: dbURL.path)
        try MigrationsManager.makeMigrator().migrate(dbPool)
        return (dbPool, dir)
    }

    private nonisolated static func adaptOffMainActor(
        interceptor: AuthInterceptor,
        request: URLRequest,
        session: Session
    ) async -> Result<URLRequest, Error> {
        await Task.detached {
            await withCheckedContinuation { continuation in
                interceptor.adapt(request, for: session) { result in
                    continuation.resume(returning: result)
                }
            }
        }.value
    }

    @MainActor
    @Test func adaptSkipsPublicPathsAndInjectsBearerOffMainActor() async throws {
        let keychain = MockKeychainService(initialTokens: [.accessToken: "access-123"])
        let sessionService = SessionService(
            isRegistered: true,
            isAuthenticated: true,
            currentUserUUID: "user-1",
            defaults: nil
        )
        let manager = TokenManager(
            authAPI: StubAuthAPI(),
            keychainService: keychain,
            sessionService: sessionService
        )
        let interceptor = AuthInterceptor(tokenManager: manager)
        let afSession = Session(startRequestsImmediately: false)

        let loginURL = try #require(URL(string: "https://example.com/api/auth/login/"))
        let loginResult = await Self.adaptOffMainActor(
            interceptor: interceptor,
            request: URLRequest(url: loginURL),
            session: afSession
        )
        let adaptedLogin = try loginResult.get()
        #expect(adaptedLogin.value(forHTTPHeaderField: "Authorization") == nil)

        let refreshURL = try #require(URL(string: "https://example.com/api/auth/refresh/"))
        let refreshResult = await Self.adaptOffMainActor(
            interceptor: interceptor,
            request: URLRequest(url: refreshURL),
            session: afSession
        )
        let adaptedRefresh = try refreshResult.get()
        #expect(adaptedRefresh.value(forHTTPHeaderField: "Authorization") == nil)

        let profileURL = try #require(URL(string: "https://example.com/api/users/me/"))
        let profileResult = await Self.adaptOffMainActor(
            interceptor: interceptor,
            request: URLRequest(url: profileURL),
            session: afSession
        )
        let adaptedProfile = try profileResult.get()
        #expect(adaptedProfile.value(forHTTPHeaderField: "Authorization") == "Bearer access-123")
    }

    @MainActor
    @Test func adaptPropagatesKeychainAndRefreshFailuresOffMainActor() async throws {
        let profileURL = try #require(URL(string: "https://example.com/api/users/me/"))
        let afSession = Session(startRequestsImmediately: false)

        // 1. Системная ошибка Keychain должна пробрасываться в failure, а не отправлять запрос без токена.
        let lockedKeychain = MockKeychainService(initialTokens: [.accessToken: "access-123"])
        await lockedKeychain.setErrors(getError: KeychainError.unexpectedStatus(errSecInteractionNotAllowed))
        let lockedManager = TokenManager(
            authAPI: StubAuthAPI(),
            keychainService: lockedKeychain,
            sessionService: SessionService(defaults: nil)
        )
        let lockedInterceptor = AuthInterceptor(tokenManager: lockedManager)

        let lockedResult = await Self.adaptOffMainActor(
            interceptor: lockedInterceptor,
            request: URLRequest(url: profileURL),
            session: afSession
        )
        if case let .failure(error) = lockedResult {
            #expect((error as? KeychainError) == .unexpectedStatus(errSecInteractionNotAllowed))
        } else {
            Issue.record("Expected adapt to fail on Keychain system error")
        }

        // 2. Падение активного refreshTask должно пробрасываться в failure.
        let keychain = MockKeychainService(initialTokens: [
            .accessToken: "old-access",
            .refreshToken: "old-refresh"
        ])
        let authAPI = StubAuthAPI()
        authAPI.refreshHandler = { _ in
            try await Task.sleep(for: .milliseconds(60))
            throw AppError.noInternet
        }
        let refreshingManager = TokenManager(
            authAPI: authAPI,
            keychainService: keychain,
            sessionService: SessionService(defaults: nil)
        )
        let refreshingInterceptor = AuthInterceptor(tokenManager: refreshingManager)

        let refreshOperation = Task {
            try await refreshingManager.refreshToken()
        }
        try? await Task.sleep(for: .milliseconds(15))

        let refreshAdaptResult = await Self.adaptOffMainActor(
            interceptor: refreshingInterceptor,
            request: URLRequest(url: profileURL),
            session: afSession
        )
        if case let .failure(error) = refreshAdaptResult {
            #expect((error as? AppError) == .noInternet)
        } else {
            Issue.record("Expected adapt to propagate active refresh error")
        }

        _ = await refreshOperation.result
    }

    @MainActor
    @Test func authRepositoryLoginSavesAtomicallyAndRollsBackOnKeychainError() async throws {
        let (dbPool, dir) = try makeTestDatabase()
        defer { try? FileManager.default.removeItem(at: dir) }

        let userStorage = UserStorage(actor: UserStorageActor(dbWriter: dbPool))
        let petStorage = PetStorage(actor: PetStorageActor(dbWriter: dbPool))
        defer {
            userStorage.stop()
            petStorage.stop()
        }

        let sampleUser = UserDTO(
            uuid: "user-login-1",
            username: "tester@doby.app",
            first_name: "Иван",
            last_name: nil,
            patronymic: nil,
            avatar: nil,
            phone: nil,
            city: nil,
            bio: nil,
            pets: nil,
            photos: nil
        )

        // 1. Успешный login: сохраняет оба токена без предварительного deleteToken.
        let successKeychain = MockKeychainService()
        let successSession = SessionService(
            isRegistered: false,
            isAuthenticated: false,
            currentUserUUID: nil,
            defaults: nil
        )
        let successAPI = StubAuthAPI()
        successAPI.loginHandler = { _ in
            LoginResponse(user: sampleUser, access_token: "acc-1", refresh_token: "ref-1")
        }
        let successManager = TokenManager(
            authAPI: successAPI,
            keychainService: successKeychain,
            sessionService: successSession
        )
        let successRepo = AuthRepository(
            api: successAPI,
            storage: userStorage,
            petStorage: petStorage,
            session: successSession,
            keychain: successKeychain,
            tokenManager: successManager
        )

        try await successRepo.login(input: LoginInput(username: "tester@doby.app", password: "password123"))

        #expect(await successKeychain.deleteCallCount == 0)
        #expect(await successKeychain.saveCallCount == 2)
        #expect(await successKeychain.token(for: .accessToken) == "acc-1")
        #expect(await successKeychain.token(for: .refreshToken) == "ref-1")
        #expect(successSession.isAuthenticated)
        #expect(successSession.currentUserUUID == "user-login-1")

        // 2. Ошибка записи refreshToken откатывает accessToken и пробрасывает ошибку.
        let failingKeychain = MockKeychainService()
        await failingKeychain.setErrors(
            saveErrorsByKey: [.refreshToken: KeychainError.unexpectedStatus(errSecIO)]
        )
        let failingSession = SessionService(
            isRegistered: false,
            isAuthenticated: false,
            currentUserUUID: nil,
            defaults: nil
        )
        let failingManager = TokenManager(
            authAPI: successAPI,
            keychainService: failingKeychain,
            sessionService: failingSession
        )
        let failingRepo = AuthRepository(
            api: successAPI,
            storage: userStorage,
            petStorage: petStorage,
            session: failingSession,
            keychain: failingKeychain,
            tokenManager: failingManager
        )

        await #expect(throws: KeychainError.unexpectedStatus(errSecIO)) {
            try await failingRepo.login(input: LoginInput(username: "tester@doby.app", password: "password123"))
        }

        #expect(await failingKeychain.token(for: .accessToken) == nil)
        #expect(await failingKeychain.token(for: .refreshToken) == nil)
        #expect(!failingSession.isAuthenticated)
        #expect(failingSession.currentUserUUID == nil)
    }

    @MainActor
    @Test func authRepositoryLogoutResetsTokenManagerSessionDuringInFlightRefresh() async throws {
        let (dbPool, dir) = try makeTestDatabase()
        defer { try? FileManager.default.removeItem(at: dir) }

        let userStorage = UserStorage(actor: UserStorageActor(dbWriter: dbPool))
        let petStorage = PetStorage(actor: PetStorageActor(dbWriter: dbPool))
        defer {
            userStorage.stop()
            petStorage.stop()
        }

        let keychain = MockKeychainService(initialTokens: [
            .accessToken: "old-access",
            .refreshToken: "old-refresh"
        ])
        let session = SessionService(
            isRegistered: true,
            isAuthenticated: true,
            currentUserUUID: "user-logout-1",
            defaults: nil
        )
        let authAPI = StubAuthAPI()
        authAPI.refreshHandler = { _ in
            try? await Task.sleep(for: .milliseconds(80))
            return RefreshResponse(access: "stale-access", refresh: "stale-refresh")
        }
        let manager = TokenManager(
            authAPI: authAPI,
            keychainService: keychain,
            sessionService: session
        )
        let repository = AuthRepository(
            api: authAPI,
            storage: userStorage,
            petStorage: petStorage,
            session: session,
            keychain: keychain,
            tokenManager: manager
        )

        let refreshOperation = Task {
            try await manager.refreshToken()
        }

        try? await Task.sleep(for: .milliseconds(20))
        try await repository.logout()

        let result = await refreshOperation.result
        if case .success = result {
            Issue.record("Expected in-flight refresh to fail after logout()")
        }

        #expect(await keychain.token(for: .accessToken) == nil)
        #expect(await keychain.token(for: .refreshToken) == nil)
        #expect(!session.isAuthenticated)
        #expect(session.currentUserUUID == nil)
    }
}
