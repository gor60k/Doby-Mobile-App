import Alamofire
import CoreGraphics
import Foundation
import Testing
@testable import Doby

@Suite("Photo Management (User & Pet)")
struct PhotoManagementTests {
    @MainActor
    private final class StubUserAPI: UserAPIProtocol {
        var uploadHandler: (@Sendable (PhotoRequest) async throws -> PhotoDTO)?
        var deleteHandler: (@Sendable (Int) async throws -> EmptyDTO)?
        private(set) var deletedPhotoIDs: [Int] = []

        func getMe() async throws -> UserDTO {
            throw AppError.unknown(message: "Not implemented")
        }

        func getUser(with userUUID: String) async throws -> UserDTO {
            throw AppError.unknown(message: "Not implemented")
        }

        func updateMe(_ request: UpdateUserRequest) async throws -> UserDTO {
            throw AppError.unknown(message: "Not implemented")
        }

        func getCities() async throws -> [CityDTO] {
            throw AppError.unknown(message: "Not implemented")
        }

        func uploadPhoto(_ request: PhotoRequest) async throws -> PhotoDTO {
            guard let uploadHandler else {
                throw AppError.unknown(message: "Missing uploadHandler")
            }
            return try await uploadHandler(request)
        }

        func deletePhoto(photoId: Int) async throws -> EmptyDTO {
            deletedPhotoIDs.append(photoId)
            if let deleteHandler {
                return try await deleteHandler(photoId)
            }
            return EmptyDTO()
        }
    }

    @MainActor
    private final class StubPetAPI: PetAPIProtocol {
        var uploadHandler: (@Sendable (PhotoRequest, Int) async throws -> PhotoDTO)?
        var deleteHandler: (@Sendable (Int) async throws -> EmptyDTO)?
        private(set) var deletedPhotoIDs: [Int] = []

        func create(_ request: PetRequest) async throws -> PetDTO {
            throw AppError.unknown(message: "Not implemented")
        }

        func fetchAll(from ownerUUID: String) async throws -> [PetDTO] {
            throw AppError.unknown(message: "Not implemented")
        }

        func fetchPet(with petId: Int, from ownerUUID: String) async throws -> PetDTO {
            throw AppError.unknown(message: "Not implemented")
        }

        func delete(_ petId: Int) async throws -> EmptyDTO {
            throw AppError.unknown(message: "Not implemented")
        }

        func updatePet(_ request: UpdatePetRequest, with petId: Int) async throws -> PetDTO {
            throw AppError.unknown(message: "Not implemented")
        }

        func uploadPetPhoto(_ request: PhotoRequest, with petId: Int) async throws -> PhotoDTO {
            guard let uploadHandler else {
                throw AppError.unknown(message: "Missing uploadHandler")
            }
            return try await uploadHandler(request, petId)
        }

        func deletePetPhoto(photoId: Int) async throws -> EmptyDTO {
            deletedPhotoIDs.append(photoId)
            if let deleteHandler {
                return try await deleteHandler(photoId)
            }
            return EmptyDTO()
        }
    }

    @MainActor
    @Test func userRepositoryUploadsSinglePhotoAndDeletesMainPhotoWithFallback() async throws {
        let dbWriter = try DatabaseManager.makeInMemoryDatabase()
        let userStorage = UserStorage(actor: UserStorageActor(dbWriter: dbWriter))
        let petStorage = PetStorage(actor: PetStorageActor(dbWriter: dbWriter))
        let cityStorage = CityStorage(actor: CityStorageActor(dbWriter: dbWriter), defaults: nil)
        let userUUID = "user-photo-test-uuid"
        let session = SessionService(currentUserUUID: userUUID, defaults: nil)
        let api = StubUserAPI()

        let seedUser = User(
            uuid: userUUID,
            username: "test@doby.app",
            firstName: "Анна",
            lastName: "Смирнова",
            patronymic: nil,
            phone: nil,
            city: nil,
            bio: nil,
            pets: [],
            photos: [
                Photo(id: 1, imageURL: "photos/1.jpg", orderNumber: 1, isMain: true)
            ]
        )
        try await userStorage.save(seedUser)

        let repository = UserRepository(
            api: api,
            userStorage: userStorage,
            petStorage: petStorage,
            cityStorage: cityStorage,
            session: session
        )

        api.uploadHandler = { request in
            PhotoDTO(
                id: 2,
                image_url: "photos/2.jpg",
                order_number: request.order_number,
                is_main: request.is_main
            )
        }

        let afterUpload = try await repository.uploadPhoto(
            PhotoInput(image: Data([0x01, 0x02]), orderNumber: 2, isMain: false)
        )
        #expect(afterUpload.map(\.id) == [1, 2])
        #expect(afterUpload.first(where: { $0.id == 1 })?.isMain == true)
        #expect(afterUpload.first(where: { $0.id == 2 })?.isMain == false)

        let cachedAfterUpload = try await userStorage.user(uuid: userUUID)
        #expect(cachedAfterUpload?.photos?.map(\.id) == [1, 2])

        let afterDeleteMain = try await repository.deletePhoto(photoId: 1)
        #expect(api.deletedPhotoIDs == [1])
        #expect(afterDeleteMain.map(\.id) == [2])
        #expect(afterDeleteMain.first?.isMain == true)

        let cachedAfterDelete = try await userStorage.user(uuid: userUUID)
        #expect(cachedAfterDelete?.photos?.map(\.id) == [2])
        #expect(cachedAfterDelete?.photos?.first?.isMain == true)
    }

    @MainActor
    @Test func petRepositoryUploadsAndDeletesPhotosUpdatingCacheImmediately() async throws {
        let dbWriter = try DatabaseManager.makeInMemoryDatabase()
        let userStorage = UserStorage(actor: UserStorageActor(dbWriter: dbWriter))
        let petStorage = PetStorage(actor: PetStorageActor(dbWriter: dbWriter))
        let ownerUUID = "owner-photo-test-uuid"
        let session = SessionService(currentUserUUID: ownerUUID, defaults: nil)
        let api = StubPetAPI()

        let owner = User(
            uuid: ownerUUID,
            username: "owner@doby.app",
            firstName: "Анна",
            lastName: "Смирнова",
            patronymic: nil,
            phone: nil,
            city: nil,
            bio: nil,
            pets: nil,
            photos: nil
        )
        try await userStorage.save(owner)

        let seedPet = Pet(
            id: 42,
            petType: .dog,
            ownerUUID: ownerUUID,
            name: "Варя",
            age: 3,
            gender: .female,
            height: 45,
            weight: 16,
            breedName: "Корги",
            dietType: "Сухой корм",
            dietPatterns: "2 раза в день",
            warningTags: [],
            specificTags: [],
            additionalInfo: "",
            dietAdditionalInfo: "",
            photos: [
                Photo(id: 10, imageURL: "pets/10.jpg", orderNumber: 1, isMain: true)
            ]
        )
        try await petStorage.update(seedPet)

        let repository = PetRepository(api: api, storage: petStorage, session: session)

        api.uploadHandler = { request, _ in
            PhotoDTO(
                id: 11,
                image_url: "pets/11.jpg",
                order_number: request.order_number,
                is_main: request.is_main
            )
        }

        let afterUpload = try await repository.uploadPetPhoto(
            PhotoInput(image: Data([0xAA]), orderNumber: 2, isMain: false),
            with: 42
        )
        #expect(afterUpload.map(\.id) == [10, 11])

        let afterDeleteMain = try await repository.deletePetPhoto(photoId: 10, petId: 42)
        #expect(api.deletedPhotoIDs == [10])
        #expect(afterDeleteMain.map(\.id) == [11])
        #expect(afterDeleteMain.first?.isMain == true)

        let cachedPet = try await petStorage.pet(id: 42)
        #expect(cachedPet?.photos.map(\.id) == [11])
        #expect(cachedPet?.photos.first?.isMain == true)
    }

    @Test func nextOrderNumberHandlesEmptyGapsAndUpperBound() {
        #expect(Photo.nextOrderNumber(for: []) == 1)

        let photosWithGap = [
            Photo(id: 1, imageURL: "a.jpg", orderNumber: 1, isMain: true),
            Photo(id: 3, imageURL: "c.jpg", orderNumber: 5, isMain: false)
        ]
        #expect(Photo.nextOrderNumber(for: photosWithGap) == 6)

        let photosAtCeiling = [
            Photo(id: 1, imageURL: "a.jpg", orderNumber: 1, isMain: true),
            Photo(id: 2, imageURL: "b.jpg", orderNumber: 100, isMain: false)
        ]
        #expect(Photo.nextOrderNumber(for: photosAtCeiling) == 2)
    }
}

@Suite("Fullscreen Gallery Uniform Frame")
struct FullscreenGalleryFrameTests {
    @Test func computesUniformFourByFiveFrameForPortraitAndLandscape() {
        let portrait = ZoomablePhotoScrollView.uniformFrameSize(
            in: CGSize(width: 393, height: 852)
        )
        #expect(portrait.width == 393)
        #expect(portrait.height == 491)

        let landscape = ZoomablePhotoScrollView.uniformFrameSize(
            in: CGSize(width: 852, height: 393)
        )
        let expectedHeight = floor(393 * ZoomablePhotoScrollView.maxHeightFraction)
        let expectedWidth = floor(expectedHeight * ZoomablePhotoScrollView.uniformAspectRatio)
        #expect(landscape.height == expectedHeight)
        #expect(landscape.width == expectedWidth)

        let zero = ZoomablePhotoScrollView.uniformFrameSize(in: .zero)
        #expect(zero == .zero)
    }
}

@Suite("APIClient EmptyDTO Handling")
struct APIClientEmptyDTOTests {
    private nonisolated final class StubURLProtocol: URLProtocol, @unchecked Sendable {
        nonisolated(unsafe) static var responseProvider: ((URLRequest) -> (Int, Data))?

        override class func canInit(with request: URLRequest) -> Bool { true }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

        override func startLoading() {
            guard let url = request.url, let provider = Self.responseProvider else {
                client?.urlProtocol(self, didFailWithError: URLError(.badURL))
                return
            }
            let (statusCode, body) = provider(request)
            let response = HTTPURLResponse(
                url: url,
                statusCode: statusCode,
                httpVersion: "HTTP/1.1",
                headerFields: ["Content-Type": "application/json"]
            )!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            if !body.isEmpty {
                client?.urlProtocol(self, didLoad: body)
            }
            client?.urlProtocolDidFinishLoading(self)
        }

        override func stopLoading() {}
    }

    private nonisolated struct DummyDeleteEndpoint: APIEndpointProtocol {
        typealias Response = EmptyDTO

        var baseURL: URL { URL(string: "https://example.test/api")! }
        var path: String { "/users/me/photos/7/" }
        var method: Doby.HTTPMethod { .delete }
    }

    @Test func acceptsEmpty204AndNonEmpty200BodiesForEmptyDTO() async throws {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [StubURLProtocol.self]
        let session = Session(configuration: config)
        let client = APIClient(session: session)

        StubURLProtocol.responseProvider = { _ in (204, Data()) }
        _ = try await client.request(DummyDeleteEndpoint())

        StubURLProtocol.responseProvider = { _ in
            (201, Data(#"{"id":7,"image_url":"u/7.jpg","order_number":1,"is_main":true}"#.utf8))
        }
        _ = try await client.request(DummyDeleteEndpoint())

        StubURLProtocol.responseProvider = { _ in
            (200, Data(#""Фото успешно удалено""#.utf8))
        }
        _ = try await client.request(DummyDeleteEndpoint())
    }
}
