import Alamofire
import Foundation
import os

nonisolated final class APIClient: APIClientProtocol {
    private static let emptyResponseCodes = Set(200..<300)
    private static let iso8601FractionalStyle = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
    private static let iso8601StandardStyle = Date.ISO8601FormatStyle(includingFractionalSeconds: false)

    private let session: Session
    private let logger = LogService.shared.network

    init(session: Session) {
        self.session = session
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

    private func decode<Response: Decodable & Sendable>(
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
            return try Self.makeDecoder().decode(Response.self, from: data)
        } catch {
            logger.error(
                "Failed to decode \(String(describing: Response.self), privacy: .public): \(String(describing: error), privacy: .private)"
            )
            throw AppError.invalidResponse
        }
    }

    static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)

            if let date = try? Self.iso8601FractionalStyle.parse(dateString) {
                return date
            }

            if let date = try? Self.iso8601StandardStyle.parse(dateString) {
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
