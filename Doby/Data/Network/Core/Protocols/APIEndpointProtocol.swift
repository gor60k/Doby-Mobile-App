import Alamofire
import Foundation

nonisolated protocol APIEndpointProtocol: URLRequestConvertible, Sendable {
    associatedtype Response: Decodable & Sendable

    var baseURL: URL { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String]? { get }
    var isMultipart: Bool { get }

    func encodeBody() throws -> Data?
    func encodeMultipart(to formData: MultipartFormData)
}

nonisolated extension APIEndpointProtocol {
    var headers: [String: String]? { nil }
    var isMultipart: Bool { false }

    func encodeBody() throws -> Data? { nil }
    func encodeMultipart(to formData: MultipartFormData) {}

    func asURLRequest() throws -> URLRequest {
        let url = baseURL.appendingPathComponent(path)
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue

        if let body = try encodeBody() {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        headers?.forEach { request.setValue($1, forHTTPHeaderField: $0) }

        return request
    }
}
