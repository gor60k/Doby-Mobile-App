import Foundation

nonisolated struct Message: Codable, Identifiable, Hashable, Sendable {
    let id: Int64

    let senderUUID: String
    let text: String
    let originalFileName: String

    let messageType: MessageType
    let isRead: Bool
    let dtCreated: Date

    let mediaURL: String
    var isPinned: Bool = false
}
