import Foundation

nonisolated enum APIPathPolicy {
    static let publicAuthPaths: Set<String> = [
        "/auth/login",
        "/auth/register",
        "/auth/token",
        "/auth/token/refresh",
        "/auth/refresh"
    ]

    static let nonRetriableAuthPaths: Set<String> = publicAuthPaths.union([
        "/auth/logout"
    ])

    private static let sensitiveLogPathPrefixes: [String] = [
        "/auth/"
    ]

    private static let sensitiveLogExactPaths: Set<String> = nonRetriableAuthPaths

    static func normalizedAPIPath(from url: URL?) -> String? {
        guard let path = url?.path, !path.isEmpty else { return nil }
        return normalizedAPIPath(from: path)
    }

    static func normalizedAPIPath(from rawPath: String) -> String? {
        guard !rawPath.isEmpty else { return nil }

        var path = rawPath.lowercased()

        if path == "/api" {
            return "/"
        }

        if path.hasPrefix("/api/") {
            path = String(path.dropFirst(4))
        }

        while path.count > 1 && path.hasSuffix("/") {
            path.removeLast()
        }

        return path
    }

    static func isPublicAuthPath(_ url: URL?) -> Bool {
        guard let path = normalizedAPIPath(from: url) else { return false }
        return publicAuthPaths.contains(path)
    }

    static func isNonRetriableAuthPath(_ url: URL?) -> Bool {
        guard let path = normalizedAPIPath(from: url) else { return false }
        return nonRetriableAuthPaths.contains(path)
    }

    static func isSensitivePath(_ rawPath: String) -> Bool {
        guard let path = normalizedAPIPath(from: rawPath) else { return false }
        if sensitiveLogExactPaths.contains(path) {
            return true
        }
        return sensitiveLogPathPrefixes.contains { path.hasPrefix($0) }
    }
}
