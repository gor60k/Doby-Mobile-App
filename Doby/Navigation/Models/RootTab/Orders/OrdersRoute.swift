enum OrdersRoute: Hashable {
    case orderTypes
    case sitters(OrderType)
    case profile(uuid: String)
    case petProfile(id: Int)
    case chatRoom(id: Int)
}
