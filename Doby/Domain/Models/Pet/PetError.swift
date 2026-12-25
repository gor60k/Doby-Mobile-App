import Foundation

enum PetError: LocalizedError, Equatable {
    case notAuthorized
    case notFound
    case invalidName
    case invalidBreed
    case invalidHeight
    case invalidWeight
    case missingPhotos
    case photoUploadFailed
    case loadFailed
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .notAuthorized: "Требуется авторизация"
        case .notFound: "Питомец не найден"
        case .invalidName: "Введите корректную кличку"
        case .invalidBreed: "Укажите породу питомца"
        case .invalidHeight: "Укажите рост питомца больше 0 см"
        case .invalidWeight: "Укажите вес питомца больше 0 кг"
        case .missingPhotos: "Добавьте хотя бы одну фотографию питомца"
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
