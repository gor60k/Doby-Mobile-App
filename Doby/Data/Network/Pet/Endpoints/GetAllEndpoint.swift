import Foundation

nonisolated struct FetchAllEndpoint: APIEndpointProtocol {
    typealias Response = [PetDTO]

    let ownerUUID: String

    var baseURL: URL { APIConstants.baseURL }
    var path: String { "/pets/\(ownerUUID)/all/" }
    var method: HTTPMethod { .get }
}
