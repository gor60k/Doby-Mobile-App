import Foundation
import GRDB

struct PetRecord: Codable, Identifiable, FetchableRecord, PersistableRecord {
    nonisolated enum Columns {
        static let id = Column("id")
        static let ownerUUID = Column("owner_uuid")
    }

    nonisolated static let databaseTableName = "pets"
    nonisolated static let databaseColumnEncodingStrategy: DatabaseColumnEncodingStrategy = .convertToSnakeCase
    nonisolated static let databaseColumnDecodingStrategy: DatabaseColumnDecodingStrategy = .convertFromSnakeCase

    nonisolated static let photos = hasMany(
        PetPhotoRecord.self,
        key: "photos"
    ).order(PetPhotoRecord.Columns.orderNumber)

    nonisolated static let owner = belongsTo(
        UserRecord.self,
        using: ForeignKey(["owner_uuid"])
    )

    let id: Int
    let petType: PetType
    let ownerUuid: String
    let name: String
    let age: Int
    let gender: PetGender
    let height: Int
    let weight: Int
    let breedName: String
    let dietType: String
    let dietPatterns: String
    let warningTags: [String]
    let specificTags: [String]
    let additionalInfo: String
    let dietAdditionalInfo: String
}

extension PetRecord {
    nonisolated static func replaceAll(
        _ items: [PetSnapshot],
        ownerUuid: String,
        in db: Database
    ) throws {
        let ids = items.map(\.pet.id)

        try PetRecord
            .filter(Columns.ownerUUID == ownerUuid)
            .filter(!ids.contains(Columns.id))
            .deleteAll(db)

        for item in items {
            try item.pet.save(db)
            try PetPhotoRecord
                .filter(PetPhotoRecord.Columns.petId == item.pet.id)
                .deleteAll(db)
            for photo in item.photos {
                try photo.save(db)
            }
        }
    }
}
