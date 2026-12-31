import Foundation

nonisolated struct DeletePetPhotoEndpoint: APIEndpointProtocol {
    typealias Response = EmptyDTO

    let photoId: Int

    var baseURL: URL { APIConstants.baseURL }
    var path: String { "/pets/photos/\(photoId)/" }
    var method: HTTPMethod { .delete }
}
