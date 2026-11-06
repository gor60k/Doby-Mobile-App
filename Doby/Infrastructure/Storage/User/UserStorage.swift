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

    /// nil, пока в кэше нет пользователя
    private(set) var user: User?

    init(actor: UserStorageActor) {
        self.actor = actor
    }

    // MARK: - Подписка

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

    // MARK: - Полная синхронизация (GetMe, GetUser: сервер отдаёт всё)

    func save(_ user: User) async throws {
        let snapshot = UserRecordMapper.mapToRecord(from: user)
        try await actor.save(snapshot)
    }

    // MARK: - Точечные обновления (экран настроек)

    /// Обновить поля профиля и город. Фото и питомцы не затрагиваются.
    func updateProfile(_ user: User) async throws {
        let snapshot = UserRecordMapper.mapToRecord(from: user)
        try await actor.updateProfile(snapshot.user, city: snapshot.city)
    }

    /// Заменить фото пользователя (после UploadUserPhoto или удаления фото)
//    func updatePhotos(_ user: User) async throws {
//        let snapshot = UserRecordMapper.mapToRecord(from: user)
//        try await actor.updatePhotos(snapshot.photos, userUUID: snapshot.user.uuid)
//    }
    
    func updatePhotos(_ photos: [Photo], userUUID: String) {
        let records = photos.enumerated().map { index, photo in
            UserPhotoRecordMapper.mapToRecord(from: photo, userUUID: "")
        }
    }

    // MARK: - Чтение

    /// Разовое чтение, например чужого профиля
    func user(uuid: String) async throws -> User? {
        try await actor.fetch(uuid: uuid).map(UserRecordMapper.mapToDomain(from:))
    }

    // MARK: - Удаление и очистка

    func remove(uuid: String) async throws {
        try await actor.delete(uuid: uuid)
    }

    /// Логаут или удаление аккаунта
    func clear() async throws {
        let uuid = userUUID
        stop()
        if let uuid { try await actor.delete(uuid: uuid) }
    }
}
