import Foundation

nonisolated enum APIConstants {
    static let baseURL: URL = {
        #if DEBUG
        if let envValue = ProcessInfo.processInfo.environment["API_BASE_URL"],
           let url = validURL(from: envValue) {
            return url
        }
        #endif

        if let plistValue = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String,
           let url = validURL(from: plistValue) {
            return url
        }

        #if DEBUG
        #if targetEnvironment(simulator)
        let fallback = "http://localhost:80/api"
        #else
        let fallback = "https://frowsier-hungerly-thad.ngrok-free.dev/api"
        #endif
        guard let url = validURL(from: fallback) else {
            preconditionFailure("Invalid fallback API_BASE_URL: \(fallback)")
        }
        return url
        #else
        preconditionFailure("API_BASE_URL must be configured in Info.plist for Release builds")
        #endif
    }()

    private static func validURL(from rawValue: String) -> URL? {
        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let url = URL(string: trimmed),
              let scheme = url.scheme,
              !scheme.isEmpty,
              url.host != nil else {
            return nil
        }
        return url
    }
}

nonisolated extension APIConstants {
    static func getImageBaseURL() -> URL {
        if baseURL.lastPathComponent == "api" {
            return baseURL.deletingLastPathComponent()
        }

        return baseURL
    }
}
