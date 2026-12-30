import Foundation

final class AuthAPI: AuthAPIProtocol {
    private let publicClient: APIClientProtocol
    private let authorizedClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.publicClient = apiClient
        self.authorizedClient = apiClient
    }

    init(
        publicClient: APIClientProtocol,
        authorizedClient: APIClientProtocol
    ) {
        self.publicClient = publicClient
        self.authorizedClient = authorizedClient
    }

    func register(_ request: RegisterRequest) async throws -> RegisterResponse {
        try await publicClient.request(RegisterEndpoint(request: request))
    }

    func login(_ request: LoginRequest) async throws -> LoginResponse {
        try await publicClient.request(LoginEndpoint(request: request))
    }

    func logout() async throws {
        _ = try await authorizedClient.request(LogoutEndpoint())
    }

    func delete() async throws {
        _ = try await authorizedClient.request(DeleteMeEndpoint())
    }

    func refresh(_ request: RefreshRequest) async throws -> RefreshResponse {
        try await publicClient.request(RefreshEndpoint(request: request))
    }
}
