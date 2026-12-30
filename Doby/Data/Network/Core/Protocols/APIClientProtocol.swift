import Foundation

nonisolated protocol APIClientProtocol: Sendable {
    func request<E: APIEndpointProtocol>(_ endpoint: E) async throws -> E.Response
}
