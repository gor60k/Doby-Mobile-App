import Foundation
import GRDB

struct PetPhotoRecord: Codable, Identifiable, FetchableRecord, PersistableRecord {
    nonisolated enum Columns {
        static let id = Column("id")
        static let petId = Column("pet_id")
        static let orderNumber = Column("order_number")
    }

    nonisolated static let databaseTableName: String = "pet_photos"
    nonisolated static let databaseColumnDecodingStrategy: DatabaseColumnDecodingStrategy = .convertFromSnakeCase
    nonisolated static let databaseColumnEncodingStrategy: DatabaseColumnEncodingStrategy = .convertToSnakeCase

    nonisolated static let pet = belongsTo(PetRecord.self)

    let id: Int
    let petId: Int
    let imageUrl: String
    let orderNumber: Int
    let isMain: Bool
}
