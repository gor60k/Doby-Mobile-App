import Foundation

enum PetError: LocalizedError {
    case notAuthorized
    case notFound
    case invalidName
    case photoUploadFailed
    case loadFailed
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .notAuthorized: "Требуется авторизация"
        case .notFound: "Питомец не найден"
        case .invalidName: "Введите корректную кличку"
        case .photoUploadFailed: "Не удалось загрузить фото"
        case .loadFailed: "Не удалось загрузить данные"
        case .unknown: "Неизвестная ошибка"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .notAuthorized: "Войдите в аккаунт снова"
        case .loadFailed, .photoUploadFailed: "Попробуйте ещё раз"
        default: nil
        }
    }
}
