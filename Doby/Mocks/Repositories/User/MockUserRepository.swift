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
        return user?.photos ?? []
    }
}
