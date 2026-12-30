import Alamofire
import Foundation
import os

nonisolated final class NetworkLogService: EventMonitor {
    static let maxLoggedBodyBytes = 4_096

    private static let redactedHeaders: Set<String> = [
        "authorization",
        "proxy-authorization",
        "cookie",
        "set-cookie",
        "x-api-key"
    ]

    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "com.doby.app",
        category: "network"
    )

    func requestDidFinish(_ request: Request) {
        #if DEBUG
        guard let httpRequest = request.request else { return }

        let method = httpRequest.httpMethod ?? "UNKNOWN"
        let urlString = Self.sanitizedURLString(from: httpRequest.url)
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
        let urlString = Self.sanitizedURLString(from: response.request?.url)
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

    static func sanitizedURLString(from url: URL?) -> String {
        guard let url else { return "" }
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return url.path
        }
        components.query = nil
        components.fragment = nil
        return components.string ?? url.path
    }

    static func sanitizeHeaders(_ headers: [String: String]) -> String {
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

    static func isSensitivePath(_ path: String) -> Bool {
        APIPathPolicy.isSensitivePath(path)
    }

    static func formatBody(_ data: Data, maxBytes: Int = maxLoggedBodyBytes) -> String {
        if data.count > maxBytes {
            if let truncatedText = utf8Prefix(of: data, maxBytes: maxBytes) {
                return "\(truncatedText)… <truncated, total \(data.count) bytes>"
            }
            return "<binary \(data.count) bytes>"
        }

        if let jsonObject = try? JSONSerialization.jsonObject(with: data),
           let prettyData = try? JSONSerialization.data(withJSONObject: jsonObject, options: .prettyPrinted),
           let prettyJSON = String(data: prettyData, encoding: .utf8) {
            if prettyData.count > maxBytes,
               let truncatedJSON = utf8Prefix(of: prettyData, maxBytes: maxBytes) {
                return "\(truncatedJSON)… <truncated, total \(data.count) bytes>"
            }
            return prettyJSON
        }
        if let text = String(data: data, encoding: .utf8) {
            return text
        }
        return "<binary \(data.count) bytes>"
    }

    private static func utf8Prefix(of data: Data, maxBytes: Int) -> String? {
        guard maxBytes > 0 else { return "" }
        let upperBound = min(data.count, maxBytes)
        let minBound = max(1, upperBound - 3)

        for length in stride(from: upperBound, through: minBound, by: -1) {
            if let text = String(data: data.prefix(length), encoding: .utf8) {
                return text
            }
        }
        return nil
    }
}
