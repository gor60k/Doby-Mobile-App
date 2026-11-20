import Foundation
import Observation

enum UserStorageError: Error {
    case noCurrentUser
}

@MainActor
@Observable
final class UserStorage {
    private let actor: UserStorageActor
    private var userUUID: String?
    
    @ObservationIgnored private var observationTask: Task<Void, Never>?
    
    private(set) var user: User?

    init(actor: UserStorageActor) {
        self.actor = actor
    }

    func start(userUUID: String) {
        guard self.userUUID != userUUID else { return }
        stop()
        self.userUUID = userUUID

        let source = actor.observe(uuid: userUUID)
        observationTask = Task { [weak self] in
            do {
                for try await snapshot in source {
                    self?.user = snapshot.map(UserRecordMapper.mapToDomain(from:))
                }
            } catch {
                // залогировать через LogService
            }
        }
    }

    func stop() {
        observationTask?.cancel()
        observationTask = nil
        userUUID = nil
        user = nil
    }

    func save(_ user: User) async throws {
        let snapshot = UserRecordMapper.mapToRecord(from: user)
        try await actor.save(snapshot)
    }
    
    func cachedUser(uuid: String) async -> User? {
        if let user, user.uuid == uuid { return user }
        return try? await self.user(uuid: uuid)
    }
    
    func restore(userUUID: String?) {
        if let userUUID { start(userUUID: userUUID) }
    }

    func updateProfile(_ user: User) async throws {
        let snapshot = UserRecordMapper.mapToRecord(from: user)
        try await actor.updateProfile(snapshot.user, city: snapshot.city)
    }
    
    func updatePhotos(_ photos: [Photo], userUUID: String) async throws {
        let records = photos.map {
            UserPhotoRecordMapper.mapToRecord(from: $0, userUUID: userUUID)
        }
        try await actor.updatePhotos(records, userUUID: userUUID)
    }

    func user(uuid: String) async throws -> User? {
        try await actor.fetch(uuid: uuid).map(UserRecordMapper.mapToDomain(from:))
    }

    func remove(uuid: String) async throws {
        try await actor.delete(uuid: uuid)
    }

    func clear(userUUID: String?) async throws {
        stop()
        if let userUUID { try await actor.delete(uuid: userUUID) }
    }
}
