import Foundation
import GRDB

struct CityRecord: Codable, FetchableRecord, PersistableRecord {
    nonisolated enum Columns {
        static let id = Column("id")
        static let name = Column("name")
    }

    nonisolated static let databaseTableName: String = "cities"
    nonisolated static let databaseColumnEncodingStrategy: DatabaseColumnEncodingStrategy = .convertToSnakeCase
    nonisolated static let databaseColumnDecodingStrategy: DatabaseColumnDecodingStrategy = .convertFromSnakeCase

    var id: Int
    var name: String
    var translit: String
}
