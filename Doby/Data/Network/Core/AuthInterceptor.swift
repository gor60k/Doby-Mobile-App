import Alamofire
import Foundation

nonisolated final class AuthInterceptor: RequestInterceptor {
    private let tokenManager: TokenManager

    init(tokenManager: TokenManager) {
        self.tokenManager = tokenManager
    }

    func adapt(
        _ urlRequest: URLRequest,
        for session: Session,
        completion: @escaping @Sendable (Result<URLRequest, Error>) -> Void
    ) {
        if APIPathPolicy.isPublicAuthPath(urlRequest.url) {
            completion(.success(urlRequest))
            return
        }

        Task {
            do {
                if let token = try await tokenManager.getValidToken() {
                    var request = urlRequest
                    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
                    completion(.success(request))
                } else {
                    completion(.success(urlRequest))
                }
            } catch {
                completion(.failure(error))
            }
        }
    }

    func retry(
        _ request: Request,
        for session: Session,
        dueTo error: Error,
        completion: @escaping @Sendable (RetryResult) -> Void
    ) {
        guard let response = request.task?.response as? HTTPURLResponse,
              response.statusCode == 401,
              request.retryCount == 0 else {
            completion(.doNotRetry)
            return
        }

        if APIPathPolicy.isNonRetriableAuthPath(request.request?.url) {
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

    private func bearerToken(from request: URLRequest?) -> String? {
        guard let header = request?.value(forHTTPHeaderField: "Authorization"),
              header.hasPrefix("Bearer ") else {
            return nil
        }
        return String(header.dropFirst("Bearer ".count))
    }
}
