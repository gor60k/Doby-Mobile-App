import Foundation

nonisolated struct DeleteUserPhotoEndpoint: APIEndpointProtocol {
    typealias Response = EmptyDTO

    let photoId: Int

    var baseURL: URL { APIConstants.baseURL }
    var path: String { "/users/me/photos/\(photoId)/" }
    var method: HTTPMethod { .delete }
}
