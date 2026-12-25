import Foundation
import GRDB

struct ChatParticipantRecord: Codable, FetchableRecord, PersistableRecord {
    nonisolated enum Columns {
        static let chatId = Column("chatId")
        static let userUUID = Column("userUUID")
    }

    var chatId: Int64
    var userUUID: String

    nonisolated static let databaseTableName = "chat_participants"
}
