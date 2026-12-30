import Foundation
import GRDB

struct UserPhotoRecord: Codable, Identifiable, FetchableRecord, PersistableRecord {
    nonisolated enum Columns {
        static let id = Column("id")
        static let userUUID = Column("user_uuid")
        static let orderNumber = Column("order_number")
    }

    nonisolated static let databaseTableName: String = "user_photos"
    nonisolated static let databaseColumnDecodingStrategy: DatabaseColumnDecodingStrategy = .convertFromSnakeCase
    nonisolated static let databaseColumnEncodingStrategy: DatabaseColumnEncodingStrategy = .convertToSnakeCase

    nonisolated static let user = belongsTo(UserRecord.self)

    let id: Int
    let userUuid: String
    let imageUrl: String
    let orderNumber: Int
    let isMain: Bool
}
