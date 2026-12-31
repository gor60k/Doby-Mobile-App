import Foundation
import GRDB
import Observation
import os

@MainActor
@Observable
final class PetStorage {
    private let actor: PetStorageActor
    private let logService = LogService.shared
    private var ownerUUID: String?
    @ObservationIgnored nonisolated(unsafe) private var observationTask: Task<Void, Never>?

    /// nil, пока первая выборка из БД не пришла
    private(set) var pets: [Pet]?

    init(actor: PetStorageActor) {
        self.actor = actor
    }

    deinit {
        observationTask?.cancel()
    }

    // MARK: - Подписка

    /// Вызывать после входа или при смене пользователя
    func start(ownerUUID: String) {
        guard self.ownerUUID != ownerUUID else { return }
        stop()
        self.ownerUUID = ownerUUID

        let source = actor.observeAll(ownerUUID: ownerUUID)
        observationTask = Task { [weak self] in
            do {
                for try await items in source {
                    guard let self, self.ownerUUID == ownerUUID, !Task.isCancelled else { return }
                    self.pets = PetRecordMapper.mapToDomain(from: items)
                }
            } catch is CancellationError {
                return
            } catch {
                self?.logService.database.error("Pets observation failed: \(error.localizedDescription)")
            }
        }
    }

    /// Вызывать при логауте
    func stop() {
        observationTask?.cancel()
        observationTask = nil
        ownerUUID = nil
        pets = nil
    }

    // MARK: - Кэш (память + SQLite fallback)

    func cachedPets(ownerUUID: String) async -> [Pet]? {
        if self.ownerUUID == ownerUUID, let pets {
            return pets.isEmpty ? nil : pets
        }

        do {
            let snapshots = try await actor.fetchAll(ownerUUID: ownerUUID)
            guard !snapshots.isEmpty else { return nil }
            return PetRecordMapper.mapToDomain(from: snapshots)
        } catch {
            logService.database.error("Failed to read cached pets: \(error.localizedDescription)")
            return nil
        }
    }

    func cachedPet(id: Int) async -> Pet? {
        if let pet = pets?.first(where: { $0.id == id }) {
            return pet
        }

        do {
            return try await pet(id: id)
        } catch {
            logService.database.error("Failed to read cached pet \(id): \(error.localizedDescription)")
            return nil
        }
    }

    // MARK: - CRUD

    func set(_ pets: [Pet], ownerUUID: String? = nil) async throws {
        guard let targetOwnerUUID = ownerUUID ?? self.ownerUUID else {
            logService.database.warning("PetStorage.set skipped: target ownerUUID is nil")
            return
        }
        let items = PetRecordMapper.mapToRecord(from: pets)
        try await actor.replaceAll(items, ownerUUID: targetOwnerUUID)
    }

    func update(_ pet: Pet) async throws {
        let snapshot = PetRecordMapper.mapToRecord(from: pet)
        try await actor.save(snapshot.pet, with: snapshot.photos)
    }

    @discardableResult
    func patch(with petId: Int, mutate: @escaping @Sendable (inout Pet) -> Void) async throws -> Pet? {
        try await actor.patch(with: petId, mutate: mutate)
    }

    func remove(id: Int) async throws {
        try await actor.delete(by: id)
    }

    func clear(ownerUUID: String? = nil) async throws {
        guard let targetOwnerUUID = ownerUUID ?? self.ownerUUID else {
            logService.database.warning("PetStorage.clear skipped: target ownerUUID is nil")
            return
        }
        try await actor.deleteAll(ownerUUID: targetOwnerUUID)
    }

    func pet(id: Int) async throws -> Pet? {
        guard let record = try await actor.fetch(with: id) else { return nil }
        return PetRecordMapper.mapToDomain(from: record)
    }
}
