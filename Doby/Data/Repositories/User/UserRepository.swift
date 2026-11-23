import Foundation

final class UserRepository: UserRepositoryProtocol {
    private let api: UserAPIProtocol
    private let userStorage: UserStorage
    private let petStorage: PetStorage
    private let cityStorage: CityStorage
    private let session: SessionService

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

    // MARK: - Кэш (синхронно, без сети)

//    func cachedMe() async -> User? {
//        guard let uuid = session.currentUserUUID else { return nil }
//        return await userStorage.cachedUser(uuid: uuid)
//    }
    
    func cachedMe() async -> User? {
        let uuid = await session.currentUserUUID
        print("cache: session uuid =", uuid as Any)
        guard let uuid else { return nil }

        do {
            let user = try await userStorage.user(uuid: uuid)
            print("cache: db user found =", user != nil)
            return user
        } catch {
            print("cache: db read error =", error)
            return nil
        }
    }

    // MARK: - Сеть (всегда ходит на бэкенд и обновляет кэш)

    func getMe() async throws -> User {
        let response = try await api.getMe()
        let user = UserMapper.mapToDomain(from: response)
        try await userStorage.save(user)
        
        userStorage.start(userUUID: user.uuid)
        
        return user
        
        print("getMe: saving uuid =", user.uuid, "session uuid =", await session.currentUserUUID as Any)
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
        guard let uuid = userStorage.user?.uuid else {
            throw UserRepositoryError.noCurrentUser
        }
        let request = UserPhotoMapper.mapToRequest(from: input)
        let response = try await api.uploadPhoto(request)
        let photos = UserPhotoMapper.mapToDomain(from: response)
        try await userStorage.updatePhotos(photos, userUUID: uuid)
        return photos
    }
}

enum UserRepositoryError: Error {
    case noCurrentUser
}
