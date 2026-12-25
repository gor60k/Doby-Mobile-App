import Foundation

nonisolated struct RefreshEndpoint: APIEndpointProtocol {
    typealias Response = RefreshResponse

    let request: RefreshRequest

    var baseURL: URL { APIConstants.baseURL }
    var path: String { "/auth/token/refresh/" }
    var method: HTTPMethod { .post }

    func encodeBody() throws -> Data? {
        try JSONEncoder().encode(request)
    }
}
