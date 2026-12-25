import Alamofire
import Foundation
import os

nonisolated final class NetworkLogService: EventMonitor {
    private static let redactedHeaders: Set<String> = [
        "authorization",
        "cookie",
        "set-cookie",
        "x-api-key"
    ]

    private static let sensitivePaths: [String] = [
        "/auth/login",
        "/auth/register",
        "/auth/token",
        "/auth/refresh"
    ]

    private let logger = Logger(subsystem: "com.doby.app", category: "network")

    func requestDidFinish(_ request: Request) {
        #if DEBUG
        guard let httpRequest = request.request else { return }

        let method = httpRequest.httpMethod ?? "UNKNOWN"
        let urlString = httpRequest.url?.absoluteString ?? ""
        let path = httpRequest.url?.path ?? ""

        logger.debug("→ \(method, privacy: .public) \(urlString, privacy: .public)")

        if let headers = httpRequest.allHTTPHeaderFields, !headers.isEmpty {
            let sanitized = Self.sanitizeHeaders(headers)
            logger.debug("Headers: \(sanitized, privacy: .private)")
        }

        if Self.isSensitivePath(path) {
            logger.debug("Request Body: <redacted>")
        } else if let body = httpRequest.httpBody, !body.isEmpty {
            logger.debug("Request Body: \(Self.formatBody(body), privacy: .private)")
        }
        #endif
    }

    func request<Value>(
        _ request: DataRequest,
        didParseResponse response: DataResponse<Value, AFError>
    ) {
        let method = response.request?.httpMethod ?? "UNKNOWN"
        let path = response.request?.url?.path ?? ""
        let status = response.response?.statusCode

        #if DEBUG
        let urlString = response.request?.url?.absoluteString ?? ""
        let statusText = status.map(String.init) ?? "none"
        logger.debug("← \(method, privacy: .public) \(urlString, privacy: .public) [status: \(statusText, privacy: .public)]")

        if Self.isSensitivePath(path) {
            logger.debug("Response Body: <redacted>")
        } else if let data = response.data, !data.isEmpty {
            logger.debug("Response Body: \(Self.formatBody(data), privacy: .private)")
        }

        if let error = response.error {
            logger.error("Network error for \(method, privacy: .public) \(path, privacy: .public): \(error.localizedDescription, privacy: .public)")
        }
        #else
        if let error = response.error {
            let statusText = status.map(String.init) ?? "none"
            logger.error("Request failed: \(method, privacy: .public) \(path, privacy: .public) [status: \(statusText, privacy: .public)] \(error.localizedDescription, privacy: .public)")
        }
        #endif
    }

    private static func sanitizeHeaders(_ headers: [String: String]) -> String {
        headers
            .map { key, value in
                if redactedHeaders.contains(key.lowercased()) {
                    return "\(key): <redacted>"
                }
                return "\(key): \(value)"
            }
            .sorted()
            .joined(separator: ", ")
    }

    private static func isSensitivePath(_ path: String) -> Bool {
        let lowered = path.lowercased()
        return sensitivePaths.contains { lowered.hasPrefix($0) }
    }

    private static func formatBody(_ data: Data) -> String {
        if let jsonObject = try? JSONSerialization.jsonObject(with: data),
           let prettyData = try? JSONSerialization.data(withJSONObject: jsonObject, options: .prettyPrinted),
           let prettyJSON = String(data: prettyData, encoding: .utf8) {
            return prettyJSON
        }
        if let text = String(data: data, encoding: .utf8) {
            return text
        }
        return "<binary \(data.count) bytes>"
    }
}
