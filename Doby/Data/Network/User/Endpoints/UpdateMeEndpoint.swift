import Foundation

nonisolated struct UpdateMeEndpoint: APIEndpointProtocol {
    typealias Response = UserDTO

    let request: UpdateUserRequest

    var baseURL: URL { APIConstants.baseURL }
    var path: String { "/users/me/update/" }
    var method: HTTPMethod { .patch }

    func encodeBody() throws -> Data? {
        try JSONEncoder().encode(request)
    }
}
