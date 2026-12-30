import Foundation
import GRDB

struct ChatRecord: Codable, FetchableRecord, PersistableRecord, Identifiable {
    nonisolated enum Columns {
        static let id = Column("id")
        static let dtCreated = Column("dtCreated")
    }

    let id: Int64
    let booking: Int64?

    let dtCreated: Date
    var isPinned: Bool = false

    nonisolated static let databaseTableName = "chats"
}
