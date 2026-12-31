import Foundation
import GRDB

actor UserStorageActor {
    private let dbWriter: any DatabaseWriter

    init(dbWriter: any DatabaseWriter) {
        self.dbWriter = dbWriter
    }

    nonisolated func observe(uuid: String) -> AsyncValueObservation<UserProfileSnapshot?> {
        ValueObservation
            .tracking { db in try Self.profileRequest(uuid: uuid).fetchOne(db) }
            .values(in: dbWriter)
    }

    func save(
        _ snapshot: UserSnapshot,
        syncPhotos: Bool,
        syncPets: Bool
    ) async throws {
        try await dbWriter.write { db in
            if let city = snapshot.city {
                try city.save(db)
            }
            try snapshot.user.save(db)
            if syncPhotos {
                try Self.replacePhotos(snapshot.photos, userUUID: snapshot.user.uuid, in: db)
            }
            if syncPets {
                try PetRecord.replaceAll(snapshot.pets, ownerUuid: snapshot.user.uuid, in: db)
            }
        }
    }

    func updateProfile(_ user: UserRecord, city: CityRecord?) async throws {
        try await dbWriter.write { db in
            if let city {
                try city.save(db)
            }
            try user.save(db)
        }
    }

    func updatePhotos(_ photos: [UserPhotoRecord], userUUID: String) async throws {
        try await dbWriter.write { db in
            try Self.replacePhotos(photos, userUUID: userUUID, in: db)
        }
    }

    func patchPhotos(
        userUUID: String,
        mutate: @escaping @Sendable (inout [Photo]) -> Void
    ) async throws -> [Photo] {
        try await dbWriter.write { db in
            let existingRecords = try UserPhotoRecord
                .filter(UserPhotoRecord.Columns.userUUID == userUUID)
                .order(UserPhotoRecord.Columns.orderNumber.asc)
                .fetchAll(db)

            var photos = existingRecords.map(UserPhotoRecordMapper.mapToDomain(from:))
            mutate(&photos)

            let updatedRecords = UserPhotoRecordMapper.mapToRecord(from: photos, userUUID: userUUID)
            try Self.replacePhotos(updatedRecords, userUUID: userUUID, in: db)
            return photos
        }
    }

    func fetch(uuid: String) async throws -> UserSnapshot? {
        try await dbWriter.read { db in
            try Self.fullRequest(uuid: uuid).fetchOne(db)
        }
    }

    func delete(uuid: String) async throws {
        try await dbWriter.write { db in
            _ = try UserRecord.deleteOne(db, key: uuid)
        }
    }

    private nonisolated static func profileRequest(uuid: String) -> QueryInterfaceRequest<UserProfileSnapshot> {
        UserRecord.filter(key: uuid)
            .including(optional: UserRecord.city)
            .including(all: UserRecord.photos)
            .asRequest(of: UserProfileSnapshot.self)
    }

    private nonisolated static func fullRequest(uuid: String) -> QueryInterfaceRequest<UserSnapshot> {
        UserRecord.filter(key: uuid)
            .including(optional: UserRecord.city)
            .including(all: UserRecord.photos)
            .including(all: UserRecord.pets.including(all: PetRecord.photos))
            .asRequest(of: UserSnapshot.self)
    }

    private nonisolated static func replacePhotos(
        _ photos: [UserPhotoRecord],
        userUUID: String,
        in db: Database
    ) throws {
        try UserPhotoRecord
            .filter(UserPhotoRecord.Columns.userUUID == userUUID)
            .deleteAll(db)
        for photo in photos {
            try photo.save(db)
        }
    }
}
