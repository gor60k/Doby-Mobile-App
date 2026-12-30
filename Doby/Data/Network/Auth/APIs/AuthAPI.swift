import Foundation

final class AuthAPI: AuthAPIProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func register(_ request: RegisterRequest) async throws -> RegisterResponse {
        try await apiClient.request(RegisterEndpoint(request: request))
    }

    func login(_ request: LoginRequest) async throws -> LoginResponse {
        try await apiClient.request(LoginEndpoint(request: request))
    }

    func logout() async throws {
        _ = try await apiClient.request(LogoutEndpoint())
    }

    func delete() async throws {
        _ = try await apiClient.request(DeleteMeEndpoint())
    }

    func refresh(_ request: RefreshRequest) async throws -> RefreshResponse {
        try await apiClient.request(RefreshEndpoint(request: request))
    }
}
