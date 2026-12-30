import Foundation
import GRDB

struct MessageRecord: Codable, FetchableRecord, PersistableRecord, Identifiable {
    nonisolated enum Columns {
        static let id = Column("id")
        static let chatId = Column("chatId")
        static let dtCreated = Column("dtCreated")
    }

    let id: Int64

    let chatId: Int64
    let senderUUID: String

    var text: String
    var originalFileName: String?

    var messageType: MessageType
    var isRead: Bool
    var dtCreated: Date

    var mediaURL: String?
    var isPinned: Bool = false

    nonisolated static let databaseTableName = "messages"
}
