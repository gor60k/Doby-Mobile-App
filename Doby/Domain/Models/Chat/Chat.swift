import Foundation

nonisolated struct Chat: Codable, Identifiable, Hashable, Sendable {
    let id: Int64
    let booking: Int64

    let dtCreated: Date
    var isPinned: Bool = false
}
