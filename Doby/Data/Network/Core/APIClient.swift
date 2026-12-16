import Alamofire
import Foundation
import os

final class APIClient: APIClientProtocol {
    private static let emptyResponseCodes = Set(200..<300)

    private let session: Session
    private let decoder: JSONDecoder
    private let logService = LogService.shared
    
    init(session: Session) {
        self.session = session
        self.decoder = Self.makeDecoder()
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
            .validate(statusCode: 200..<300)
            .serializingData(emptyResponseCodes: Self.emptyResponseCodes)
            .response
        } else {
            response = await session.request(endpoint)
                .validate(statusCode: 200..<300)
                .serializingData(emptyResponseCodes: Self.emptyResponseCodes)
                .response
        }

        return try decode(response, as: E.Response.self)
    }

    private func decode<Response: Decodable>(
        _ response: DataResponse<Data, AFError>,
        as type: Response.Type
    ) throws -> Response {
        if let error = response.error, error.isExplicitlyCancelledError {
            throw AppError.cancelled
        }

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

        let data = response.data ?? Data()

        if data.isEmpty, let emptyResponse = EmptyDTO() as? Response {
            return emptyResponse
        }

        guard !data.isEmpty else {
            throw AppError.invalidResponse
        }

        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            logService.network.error(
                "Failed to decode \(String(describing: Response.self)): \(String(describing: error))"
            )
            throw AppError.invalidResponse
        }
    }

    private static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)

            let fractionalFormatter = ISO8601DateFormatter()
            fractionalFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = fractionalFormatter.date(from: dateString) {
                return date
            }

            let standardFormatter = ISO8601DateFormatter()
            standardFormatter.formatOptions = [.withInternetDateTime]
            if let date = standardFormatter.date(from: dateString) {
                return date
            }

            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Invalid ISO8601 date string: \(dateString)"
            )
        }
        return decoder
    }
}
