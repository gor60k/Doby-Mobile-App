import Alamofire
import Foundation

/// Ошибка, которую можно безопасно и понятно показать пользователю.
nonisolated enum AppError: LocalizedError, Sendable, Equatable {
    case noInternet
    case timeout
    case cancelled
    case badRequest(message: String?)
    case unauthorized(message: String?)
    case forbidden(message: String?)
    case notFound(message: String?)
    case conflict(message: String?)
    case validation(message: String?)
    case rateLimited
    case serverUnavailable
    case server(message: String?)
    case invalidResponse
    case unknown(message: String?)

    var errorDescription: String? {
        switch self {
        case .noInternet:
            return "Нет подключения к интернету"
        case .timeout:
            return "Сервер не ответил вовремя"
        case .cancelled:
            return "Запрос был отменён"
        case .badRequest(let message):
            return message ?? "Запрос содержит некорректные данные"
        case .validation(let message):
            return message ?? "Проверьте корректность введённых данных"
        case .conflict(let message):
            return message ?? "Это действие конфликтует с текущими данными"
        case .forbidden(let message):
            return message ?? "У вас нет прав для этого действия"
        case .notFound(let message):
            return message ?? "Данные не найдены"
        case .server(let message):
            return message ?? "Ошибка на стороне сервера"
        case .unknown(let message):
            return message ?? "Не удалось выполнить запрос"
        case .unauthorized(let message):
            return message ?? "Требуется повторный вход в аккаунт"
        case .rateLimited:
            return "Слишком много запросов"
        case .serverUnavailable:
            return "Сервис временно недоступен"
        case .invalidResponse:
            return "Получен некорректный ответ сервера"
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .noInternet:
            return "Проверьте подключение к интернету и попробуйте снова."
        case .timeout, .serverUnavailable, .server:
            return "Попробуйте ещё раз чуть позже."
        case .unauthorized:
            return "Войдите в аккаунт снова."
        case .rateLimited:
            return "Подождите немного и повторите попытку."
        default:
            return nil
        }
    }

    var isRetryable: Bool {
        switch self {
        case .noInternet, .timeout, .serverUnavailable, .server, .rateLimited:
            return true
        default:
            return false
        }
    }

    static func from(_ error: Error) -> AppError {
        if let appError = error as? AppError {
            return appError
        }

        if error is CancellationError {
            return .cancelled
        }

        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .cannotFindHost,
                    .cannotConnectToHost, .dnsLookupFailed:
                return .noInternet
            case .timedOut:
                return .timeout
            case .cancelled:
                return .cancelled
            default:
                return .unknown(message: nil)
            }
        }

        if let afError = error.asAFError {
            if afError.isExplicitlyCancelledError {
                return .cancelled
            }

            if case let .requestRetryFailed(retryError, _) = afError {
                return from(retryError)
            }

            if let statusCode = afError.responseCode {
                return from(statusCode: statusCode, message: nil)
            }

            if let underlyingError = afError.underlyingError {
                return from(underlyingError)
            }
        }

        return .unknown(message: nil)
    }

    static func isCancellation(_ error: Error) -> Bool {
        from(error) == .cancelled
    }

    /// Возвращает безопасную для отображения пользователю ошибку:
    /// сетевые и системные ошибки (`AFError`, `URLError`) преобразуются в `AppError`,
    /// а доменные `LocalizedError` (например, `PetError`, `UserError`) сохраняют своё сообщение.
    static func userFacingError(from error: Error) -> Error {
        let appError = from(error)

        if case .unknown(nil) = appError,
           error.asAFError == nil,
           !(error is URLError),
           let localized = error as? any LocalizedError,
           localized.errorDescription != nil {
            return error
        }

        return appError
    }

    static func from(statusCode: Int, message: String?) -> AppError {
        switch statusCode {
        case 400, 405, 415:
            return .badRequest(message: message)
        case 401:
            return .unauthorized(message: message)
        case 403:
            return .forbidden(message: message)
        case 404:
            return .notFound(message: message)
        case 409:
            return .conflict(message: message)
        case 408:
            return .timeout
        case 413, 422:
            return .validation(message: message)
        case 429:
            return .rateLimited
        case 503:
            return .serverUnavailable
        case 500...599:
            return .server(message: message)
        default:
            return .unknown(message: message)
        }
    }
}

nonisolated extension AppError {
    /// Поддерживает распространённые форматы ошибок: message, detail, error и errors.
    static func serverMessage(from data: Data?) -> String? {
        guard let data,
              let object = try? JSONSerialization.jsonObject(with: data) else {
            return nil
        }

        return findMessage(in: object)
    }

    private static func findMessage(in value: Any) -> String? {
        if let text = value as? String, !text.isEmpty {
            return text
        }

        if let values = value as? [Any] {
            return values.compactMap(findMessage(in:)).first
        }

        guard let dictionary = value as? [String: Any] else { return nil }

        for key in ["message", "detail", "error", "description", "msg", "errors"] {
            if let message = dictionary[key].flatMap(findMessage(in:)) {
                return message
            }
        }

        // Поддержка DRF-валидации вида {"email": ["Это поле обязательно."]} без утечки служебных полей (trace_id, code и т.д.)
        for fieldValue in dictionary.values {
            if let messages = fieldValue as? [Any],
               let message = messages.compactMap(findMessage(in:)).first {
                return message
            }
        }

        return nil
    }
}
