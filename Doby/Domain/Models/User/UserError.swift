import Foundation

enum UserError: LocalizedError {
    case notAuthorized
    case notFound
    case photoUploadFailed
    case loadFailed
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .notAuthorized: "Требуется авторизация"
        case .notFound: "Пользователь не найден"
        case .photoUploadFailed: "Не удалось загрузить фото"
        case .loadFailed: "Не удалось загрузить данные"
        case .unknown: "Неизвестная ошибка"
        }
    }
}
