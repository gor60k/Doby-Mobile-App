import Foundation

nonisolated struct Order: Hashable, Identifiable, Sendable {
    let id: Int
    let type: OrderType
    let executorName: String
    let dateText: String
    let timeText: String
    let serviceText: String
    let petName: String
    let status: OrderStatus
}

nonisolated enum OrderType: Hashable, Sendable {
    case boarding
    case walking
    case daycare
}

nonisolated enum OrderStatus: String, Hashable, Sendable {
    case scheduled = "запланирован"
    case inProgress = "в процессе"
    case completed = "завершен"
    case canceled = "отменен"
}
