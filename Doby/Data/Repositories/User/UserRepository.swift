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
        return await userStorage.cachedUser(uuid: uuid)
    }

    func cachedCities() async -> [City]? {
        await cityStorage.cachedCities()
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
        if let fresh = await cityStorage.freshCachedCities(), !fresh.isEmpty {
            return fresh
        }

        do {
            let response = try await api.getCities()
            let cities = CityMapper.mapToDomain(from: response)
            do {
                try await cityStorage.save(cities)
            } catch {
                logService.database.error("Failed to save cities cache: \(error.localizedDescription)")
            }
            return cities.sorted { $0.name < $1.name }
        } catch {
            if AppError.isCancellation(error) {
                throw error
            }
            if let fallback = await cityStorage.cachedCities(), !fallback.isEmpty {
                logService.network.warning(
                    "Failed to refresh cities from network, falling back to cached cities: \(error.localizedDescription, privacy: .public)"
                )
                return fallback
            }
            throw error
        }
    }

    func uploadPhoto(_ input: PhotoInput) async throws -> [Photo] {
        guard let uuid = session.currentUserUUID ?? userStorage.user?.uuid else {
            throw AppError.unauthorized(message: nil)
        }
        let request = UserPhotoMapper.mapToRequest(from: input)
        let response = try await api.uploadPhoto(request)
        let uploadedPhoto = UserPhotoMapper.mapToDomain(from: response)

        return try await userStorage.patchPhotos(userUUID: uuid) { photos in
            photos.removeAll { $0.id == uploadedPhoto.id }
            if uploadedPhoto.isMain {
                photos = photos.map {
                    Photo(
                        id: $0.id,
                        imageURL: $0.imageURL,
                        orderNumber: $0.orderNumber,
                        isMain: false
                    )
                }
            }
            photos.append(uploadedPhoto)
            photos.sort { $0.orderNumber < $1.orderNumber }
        }
    }

    func deletePhoto(photoId: Int) async throws -> [Photo] {
        guard let uuid = session.currentUserUUID ?? userStorage.user?.uuid else {
            throw AppError.unauthorized(message: nil)
        }
        _ = try await api.deletePhoto(photoId: photoId)

        return try await userStorage.patchPhotos(userUUID: uuid) { photos in
            let removedWasMain = photos.first(where: { $0.id == photoId })?.isMain ?? false
            photos.removeAll { $0.id == photoId }
            photos.sort { $0.orderNumber < $1.orderNumber }
            if removedWasMain, !photos.isEmpty, !photos.contains(where: \.isMain) {
                let first = photos[0]
                photos[0] = Photo(
                    id: first.id,
                    imageURL: first.imageURL,
                    orderNumber: first.orderNumber,
                    isMain: true
                )
            }
        }
    }
}
