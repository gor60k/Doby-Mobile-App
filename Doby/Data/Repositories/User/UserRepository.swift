import Foundation
import os

final class UserRepository: UserRepositoryProtocol {
    private let api: UserAPIProtocol
    private let userStorage: UserStorage
    private let petStorage: PetStorage
    private let cityStorage: CityStorage
    private let session: SessionService
    private let logService = LogService.shared

    init(
        api: UserAPIProtocol,
        userStorage: UserStorage,
        petStorage: PetStorage,
        cityStorage: CityStorage,
        session: SessionService
    ) {
        self.api = api
        self.userStorage = userStorage
        self.petStorage = petStorage
        self.cityStorage = cityStorage
        self.session = session
    }

    // MARK: - Кэш (без сети)

    func cachedMe() async -> User? {
        guard let uuid = session.currentUserUUID else { return nil }

        do {
            return try await userStorage.user(uuid: uuid)
        } catch {
            logService.database.error("Failed to read cached user: \(error.localizedDescription)")
            return nil
        }
    }

    // MARK: - Сеть (всегда ходит на бэкенд и обновляет кэш)

    func getMe() async throws -> User {
        let response = try await api.getMe()
        let user = UserMapper.mapToDomain(from: response)
        try await userStorage.save(user)

        userStorage.start(userUUID: user.uuid)
        petStorage.start(ownerUUID: user.uuid)

        return user
    }

    func getUser(with uuid: String) async throws -> User {
        let response = try await api.getUser(with: uuid)
        return UserMapper.mapToDomain(from: response)
    }

    func updateMe(_ input: UpdateUserInput) async throws {
        let request = UpdateUserMapper.mapToRequest(input: input)
        let response = try await api.updateMe(request)
        let user = UserMapper.mapToDomain(from: response)
        try await userStorage.updateProfile(user)
    }

    func getCities() async throws -> [City] {
        if let cached = cityStorage.cities, !cached.isEmpty {
            return cached
        }
        let response = try await api.getCities()
        let cities = CityMapper.mapToDomain(from: response)
        await cityStorage.save(cities)
        return cities
    }

    func uploadPhoto(_ input: PhotoInput) async throws -> [Photo] {
        guard let uuid = session.currentUserUUID ?? userStorage.user?.uuid else {
            throw AppError.unauthorized(message: nil)
        }
        let request = UserPhotoMapper.mapToRequest(from: input)
        let response = try await api.uploadPhoto(request)
        let photos = UserPhotoMapper.mapToDomain(from: response)
        try await userStorage.updatePhotos(photos, userUUID: uuid)
        return photos
    }
}
