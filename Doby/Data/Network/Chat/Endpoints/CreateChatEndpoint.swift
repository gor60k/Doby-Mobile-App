import Foundation

nonisolated struct CreateChatEndpoint: APIEndpointProtocol {
    typealias Response = ChatDTO

    let request: CreateChatRequest

    var baseURL: URL { APIConstants.baseURL }
    var path: String { "/chat/" }
    var method: HTTPMethod { .post }

    func encodeBody() throws -> Data? {
        try JSONEncoder().encode(request)
    }
}
