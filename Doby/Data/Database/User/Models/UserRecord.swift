import Foundation
import GRDB

struct UserRecord: Codable, FetchableRecord, PersistableRecord {
    nonisolated enum Columns {
        static let uuid = Column("uuid")
        static let cityId = Column("city_id")
    }

    nonisolated static let databaseTableName: String = "users"
    nonisolated static let databaseColumnDecodingStrategy: DatabaseColumnDecodingStrategy = .convertFromSnakeCase
    nonisolated static let databaseColumnEncodingStrategy: DatabaseColumnEncodingStrategy = .convertToSnakeCase

    nonisolated static let photos = hasMany(
        UserPhotoRecord.self,
        key: "photos",
        using: ForeignKey(["user_uuid"])
    ).order(UserPhotoRecord.Columns.orderNumber)

    nonisolated static let pets = hasMany(
        PetRecord.self,
        key: "pets",
        using: ForeignKey(["owner_uuid"])
    )

    nonisolated static let city = belongsTo(
        CityRecord.self,
        key: "city",
        using: ForeignKey(["city_id"])
    )

    let uuid: String
    var username: String
    var firstName: String?
    var lastName: String?
    var patronymic: String?
    var phone: String?
    var cityId: Int?
    var bio: String?
}
