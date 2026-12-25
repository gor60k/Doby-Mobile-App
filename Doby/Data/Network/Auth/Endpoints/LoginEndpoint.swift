import Foundation

nonisolated struct LoginEndpoint: APIEndpointProtocol {
    typealias Response = LoginResponse

    let request: LoginRequest

    var baseURL: URL { APIConstants.baseURL }
    var path: String { "/auth/login/" }
    var method: HTTPMethod { .post }

    func encodeBody() throws -> Data? {
        try JSONEncoder().encode(request)
    }
}
