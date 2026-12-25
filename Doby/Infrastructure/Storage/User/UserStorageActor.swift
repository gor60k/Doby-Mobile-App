import Foundation
import GRDB

actor UserStorageActor {
    private let dbPool: DatabasePool

    init(dbPool: DatabasePool) {
        self.dbPool = dbPool
    }

    nonisolated func observe(uuid: String) -> AsyncValueObservation<UserSnapshot?> {
        ValueObservation
            .tracking { db in try Self.request(uuid: uuid).fetchOne(db) }
            .values(in: dbPool)
    }

    func save(
        _ snapshot: UserSnapshot,
        syncPhotos: Bool,
        syncPets: Bool
    ) async throws {
        try await dbPool.write { db in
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
        try await dbPool.write { db in
            if let city {
                try city.save(db)
            }
            try user.save(db)
        }
    }

    func updatePhotos(_ photos: [UserPhotoRecord], userUUID: String) async throws {
        try await dbPool.write { db in
            try Self.replacePhotos(photos, userUUID: userUUID, in: db)
        }
    }

    func fetch(uuid: String) async throws -> UserSnapshot? {
        try await dbPool.read { db in
            try Self.request(uuid: uuid).fetchOne(db)
        }
    }

    func delete(uuid: String) async throws {
        try await dbPool.write { db in
            _ = try UserRecord.deleteOne(db, key: uuid)
        }
    }

    private nonisolated static func request(uuid: String) -> QueryInterfaceRequest<UserSnapshot> {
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
