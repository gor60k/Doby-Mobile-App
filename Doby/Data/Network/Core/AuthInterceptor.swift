import Alamofire
import Foundation

final class AuthInterceptor: RequestInterceptor {
    private static let publicAuthPaths: Set<String> = [
        "/auth/login",
        "/auth/register",
        "/auth/token",
        "/auth/token/refresh"
    ]

    private static let nonRetriableAuthPaths: Set<String> = publicAuthPaths.union([
        "/auth/logout"
    ])

    private let tokenManager: TokenManager

    init(tokenManager: TokenManager) {
        self.tokenManager = tokenManager
    }

    func adapt(
        _ urlRequest: URLRequest,
        for session: Session,
        completion: @escaping (Result<URLRequest, Error>) -> Void
    ) {
        if let path = normalizedAPIPath(from: urlRequest.url),
           Self.publicAuthPaths.contains(path) {
            completion(.success(urlRequest))
            return
        }

        Task {
            if let token = await tokenManager.getValidToken() {
                var request = urlRequest
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
                completion(.success(request))
            } else {
                completion(.success(urlRequest))
            }
        }
    }

    func retry(
        _ request: Request,
        for session: Session,
        dueTo error: Error,
        completion: @escaping (RetryResult) -> Void
    ) {
        guard let response = request.task?.response as? HTTPURLResponse,
              response.statusCode == 401,
              request.retryCount == 0 else {
            completion(.doNotRetry)
            return
        }

        if let path = normalizedAPIPath(from: request.request?.url),
           Self.nonRetriableAuthPaths.contains(path) {
            completion(.doNotRetry)
            return
        }

        let failedToken = bearerToken(from: request.request)

        Task {
            do {
                _ = try await tokenManager.refreshTokenIfNeeded(failedToken: failedToken)
                completion(.retry)
            } catch {
                completion(.doNotRetryWithError(error))
            }
        }
    }

    private func normalizedAPIPath(from url: URL?) -> String? {
        guard var path = url?.path, !path.isEmpty else { return nil }

        if path.hasPrefix("/api/") {
            path = String(path.dropFirst(4))
        }

        while path.count > 1 && path.hasSuffix("/") {
            path.removeLast()
        }

        return path
    }

    private func bearerToken(from request: URLRequest?) -> String? {
        guard let header = request?.value(forHTTPHeaderField: "Authorization"),
              header.hasPrefix("Bearer ") else {
            return nil
        }
        return String(header.dropFirst("Bearer ".count))
    }
}
