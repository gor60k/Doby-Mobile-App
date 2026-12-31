import Foundation
import GRDB

actor PetStorageActor {
    private let dbWriter: any DatabaseWriter

    init(dbWriter: any DatabaseWriter) {
        self.dbWriter = dbWriter
    }

    nonisolated func observeAll(ownerUUID: String) -> AsyncValueObservation<[PetSnapshot]> {
        ValueObservation
            .tracking { db in
                try PetRecord
                    .filter(PetRecord.Columns.ownerUUID == ownerUUID)
                    .order(PetRecord.Columns.id.asc)
                    .including(all: PetRecord.photos)
                    .asRequest(of: PetSnapshot.self)
                    .fetchAll(db)
            }
            .values(in: dbWriter)
    }

    func save(_ pet: PetRecord, with photos: [PetPhotoRecord]) async throws {
        try await dbWriter.write { db in
            try pet.save(db)
            try PetPhotoRecord
                .filter(PetPhotoRecord.Columns.petId == pet.id)
                .deleteAll(db)
            for photo in photos {
                try photo.save(db)
            }
        }
    }

    @discardableResult
    func patch(
        with petId: Int,
        mutate: @escaping @Sendable (inout Pet) -> Void
    ) async throws -> Pet? {
        try await dbWriter.write { db in
            guard let snapshot = try PetRecord
                .filter(id: petId)
                .including(all: PetRecord.photos)
                .asRequest(of: PetSnapshot.self)
                .fetchOne(db) else {
                return nil
            }

            var pet = PetRecordMapper.mapToDomain(from: snapshot)
            mutate(&pet)
            let updated = PetRecordMapper.mapToRecord(from: pet)

            try updated.pet.save(db)
            try PetPhotoRecord
                .filter(PetPhotoRecord.Columns.petId == updated.pet.id)
                .deleteAll(db)
            for photo in updated.photos {
                try photo.save(db)
            }
            return pet
        }
    }

    func replaceAll(_ items: [PetSnapshot], ownerUUID: String) async throws {
        try await dbWriter.write { db in
            try PetRecord.replaceAll(items, ownerUuid: ownerUUID, in: db)
        }
    }

    func fetch(with id: Int) async throws -> PetSnapshot? {
        try await dbWriter.read { db in
            try PetRecord.filter(id: id)
                .including(all: PetRecord.photos)
                .asRequest(of: PetSnapshot.self)
                .fetchOne(db)
        }
    }

    func fetchAll(ownerUUID: String) async throws -> [PetSnapshot] {
        try await dbWriter.read { db in
            try PetRecord
                .filter(PetRecord.Columns.ownerUUID == ownerUUID)
                .order(PetRecord.Columns.id.asc)
                .including(all: PetRecord.photos)
                .asRequest(of: PetSnapshot.self)
                .fetchAll(db)
        }
    }

    func delete(by id: Int) async throws {
        try await dbWriter.write { db in
            _ = try PetRecord.deleteOne(db, id: id)
        }
    }

    func deleteAll(ownerUUID: String) async throws {
        try await dbWriter.write { db in
            _ = try PetRecord
                .filter(PetRecord.Columns.ownerUUID == ownerUUID)
                .deleteAll(db)
        }
    }
}
