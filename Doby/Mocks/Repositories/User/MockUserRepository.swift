import Foundation

final class MockUserRepository: UserRepositoryProtocol {
    var user: User?
    private let otherUser: User
    private let cities: [City]
    private let useCache: Bool
    private let fetchError: Error?

    init(
        user: User? = nil,
        otherUser: User? = nil,
        cities: [City]? = nil,
        useCache: Bool = true,
        fetchError: Error? = nil
    ) {
        self.user = user ?? PreviewFixtures.currentUser
        self.otherUser = otherUser ?? PreviewFixtures.otherUser
        self.cities = cities ?? PreviewFixtures.cities
        self.useCache = useCache
        self.fetchError = fetchError
    }

    func getMe() async throws -> User {
        if let fetchError { throw fetchError }
        return user ?? PreviewFixtures.currentUser
    }

    func cachedMe() async -> User? {
        guard useCache else { return nil }
        return user
    }

    func cachedCities() async -> [City]? {
        guard useCache else { return nil }
        return cities
    }

    func getUser(with uuid: String) async throws -> User {
        if let fetchError { throw fetchError }
        if let user, user.uuid == uuid {
            return user
        }
        return otherUser
    }

    func updateMe(_ input: UpdateUserInput) async throws {
        if let fetchError { throw fetchError }
    }

    func getCities() async throws -> [City] {
        if let fetchError { throw fetchError }
        return cities
    }

    func uploadPhoto(_ input: PhotoInput) async throws -> [Photo] {
        if let fetchError { throw fetchError }
        var currentPhotos = user?.photos ?? []
        let nextId = (currentPhotos.map(\.id).max() ?? 0) + 1
        let newPhoto = Photo(
            id: nextId,
            imageURL: "",
            orderNumber: input.orderNumber,
            isMain: input.isMain || currentPhotos.isEmpty
        )
        if newPhoto.isMain {
            currentPhotos = currentPhotos.map {
                Photo(id: $0.id, imageURL: $0.imageURL, orderNumber: $0.orderNumber, isMain: false)
            }
        }
        currentPhotos.append(newPhoto)
        currentPhotos.sort { $0.orderNumber < $1.orderNumber }
        if let currentUser = user {
            user = User(
                uuid: currentUser.uuid,
                username: currentUser.username,
                firstName: currentUser.firstName,
                lastName: currentUser.lastName,
                patronymic: currentUser.patronymic,
                phone: currentUser.phone,
                city: currentUser.city,
                bio: currentUser.bio,
                pets: currentUser.pets,
                photos: currentPhotos
            )
        }
        return currentPhotos
    }

    func deletePhoto(photoId: Int) async throws -> [Photo] {
        if let fetchError { throw fetchError }
        var currentPhotos = user?.photos ?? []
        let removedWasMain = currentPhotos.first(where: { $0.id == photoId })?.isMain ?? false
        currentPhotos.removeAll { $0.id == photoId }
        currentPhotos.sort { $0.orderNumber < $1.orderNumber }
        if removedWasMain, !currentPhotos.isEmpty, !currentPhotos.contains(where: \.isMain) {
            let first = currentPhotos[0]
            currentPhotos[0] = Photo(
                id: first.id,
                imageURL: first.imageURL,
                orderNumber: first.orderNumber,
                isMain: true
            )
        }
        if let currentUser = user {
            user = User(
                uuid: currentUser.uuid,
                username: currentUser.username,
                firstName: currentUser.firstName,
                lastName: currentUser.lastName,
                patronymic: currentUser.patronymic,
                phone: currentUser.phone,
                city: currentUser.city,
                bio: currentUser.bio,
                pets: currentUser.pets,
                photos: currentPhotos
            )
        }
        return currentPhotos
    }
}
