import Foundation

final class MockUserRepository: UserRepositoryProtocol {

    var user: User? = User(uuid: "", username: "yeezus2013@gmail.com")

    init() {}

    func getMe() async throws -> User {
        User(uuid: "", username: "")
    }

    func cachedMe() async -> User? {
        User(uuid: "", username: "")
    }

    func cachedCities() async -> [City]? {
        [City(id: 0, name: "", translit: "")]
    }

    func getUser(with uuid: String) async throws -> User {
        User(uuid: "", username: "")
    }

    func updateMe(_ input: UpdateUserInput) async throws {}

    func getCities() async throws -> [City] {
        [
            City(id: 0, name: "", translit: "")
        ]
    }

    func uploadPhoto(_ input: PhotoInput) async throws -> [Photo] {
        [
            Photo(id: 0, imageURL: "", orderNumber: 1, isMain: true)
        ]
    }
}
