import Foundation
import Alamofire

final class APIClient: APIClientProtocol {
    private let session: Session
    private let decoder: JSONDecoder
    
    init(session: Session) {
        self.session = session
        self.decoder = JSONDecoder()
    }
    
    func request<E: APIEndpointProtocol>(_ endpoint: E) async throws -> E.Response {
        let response: DataResponse<Data, AFError>

        if endpoint.isMultipart {
            response = await session.upload(
                multipartFormData: { formData in
                    endpoint.encodeMultipart(to: formData)
                },
                with: endpoint
            )
            .serializingData()
            .response
        } else {
            response = await session.request(endpoint)
                .serializingData()
                .response
        }

        return try decode(response, as: E.Response.self)
    }

    private func decode<Response: Decodable>(
        _ response: DataResponse<Data, AFError>,
        as type: Response.Type
    ) throws -> Response {
        if let statusCode = response.response?.statusCode,
           !(200...299).contains(statusCode) {
            throw AppError.from(
                statusCode: statusCode,
                message: AppError.serverMessage(from: response.data)
            )
        }

        if let error = response.error {
            throw AppError.from(error)
        }

        guard let data = response.data else {
            throw AppError.invalidResponse
        }

        if data.isEmpty, let emptyResponse = EmptyDTO() as? Response {
            return emptyResponse
        }

        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw AppError.invalidResponse
        }
    }
}
