enum RootTab: Hashable {
    case pet
    case orders
    case chat
    case profile

    var icon: DSIcon {
        switch self {
        case .pet: return .tabPets
        case .orders: return .tabOrders
        case .chat: return .tabChat
        case .profile: return .tabProfile
        }
    }

    var title: String {
        switch self {
        case .pet: return "Питомцы"
        case .orders: return "Заказы"
        case .chat: return "Чат"
        case .profile: return "Профиль"
        }
    }
}
