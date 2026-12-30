import Alamofire
import Foundation
import GRDB
import SwiftUI
import Testing
@testable import Doby

@Suite("AppError mapping")
struct AppErrorTests {
    @Test func mapsStatusCodesCorrectly() {
        #expect(AppError.from(statusCode: 400, message: "Bad") == .badRequest(message: "Bad"))
        #expect(AppError.from(statusCode: 401, message: nil) == .unauthorized(message: nil))
        #expect(AppError.from(statusCode: 403, message: nil) == .forbidden(message: nil))
        #expect(AppError.from(statusCode: 404, message: nil) == .notFound(message: nil))
        #expect(AppError.from(statusCode: 408, message: nil) == .timeout)
        #expect(AppError.from(statusCode: 409, message: nil) == .conflict(message: nil))
        #expect(AppError.from(statusCode: 422, message: "Invalid") == .validation(message: "Invalid"))
        #expect(AppError.from(statusCode: 429, message: nil) == .rateLimited)
        #expect(AppError.from(statusCode: 503, message: nil) == .serverUnavailable)
        #expect(AppError.from(statusCode: 500, message: "Oops") == .server(message: "Oops"))
    }

    @Test func mapsSystemErrors() {
        #expect(AppError.from(CancellationError()) == .cancelled)
        #expect(AppError.from(URLError(.notConnectedToInternet)) == .noInternet)
        #expect(AppError.from(URLError(.timedOut)) == .timeout)
        #expect(AppError.from(URLError(.cancelled)) == .cancelled)
        #expect(AppError.isCancellation(AFError.explicitlyCancelled))
    }

    @Test func extractsServerMessagesSafely() {
        let detailJSON = Data(#"{"detail": "Invalid credentials"}"#.utf8)
        #expect(AppError.serverMessage(from: detailJSON) == "Invalid credentials")

        let drfValidationJSON = Data(#"{"email": ["Это поле обязательно."]}"#.utf8)
        #expect(AppError.serverMessage(from: drfValidationJSON) == "Это поле обязательно.")

        let metadataOnlyJSON = Data(#"{"trace_id": "abc-123", "code": "err_internal"}"#.utf8)
        #expect(AppError.serverMessage(from: metadataOnlyJSON) == nil)
    }

    @Test func identifiesRetryableErrorsCorrectly() {
        #expect(AppError.noInternet.isRetryable)
        #expect(AppError.timeout.isRetryable)
        #expect(AppError.serverUnavailable.isRetryable)
        #expect(AppError.server(message: nil).isRetryable)
        #expect(AppError.rateLimited.isRetryable)

        #expect(!AppError.validation(message: "Invalid").isRetryable)
        #expect(!AppError.unauthorized(message: nil).isRetryable)
        #expect(!AppError.badRequest(message: nil).isRetryable)
        #expect(!AppError.notFound(message: nil).isRetryable)
        #expect(!AppError.cancelled.isRetryable)
    }
}

@Suite("ViewModel, LoadableState & Forms")
struct UIFoundationTests {
    @MainActor
    @Test func viewModelPerformReturnsAccurateSuccessAndNormalizesErrors() async {
        let vm = ViewModel()

        let succeeded = await vm.perform { }
        #expect(succeeded)
        #expect(vm.actionError == nil)

        let cancelledByURL = await vm.perform {
            throw URLError(.cancelled)
        }
        #expect(!cancelledByURL)
        #expect(vm.actionError == nil)

        let cancelledByAF = await vm.perform {
            throw AFError.explicitlyCancelled
        }
        #expect(!cancelledByAF)
        #expect(vm.actionError == nil)

        let failedWithAF = await vm.perform {
            throw AFError.responseValidationFailed(reason: .unacceptableStatusCode(code: 500))
        }
        #expect(!failedWithAF)
        #expect((vm.actionError as? AppError) == .server(message: nil))

        let failedWithDomainError = await vm.perform {
            throw PetError.invalidName
        }
        #expect(!failedWithDomainError)
        #expect(vm.actionError?.localizedDescription == PetError.invalidName.localizedDescription)
    }

    @MainActor
    @Test func viewModelPerformRejectsReentrancy() async {
        let vm = ViewModel()
        var secondResult: Bool?

        let firstResult = await vm.perform {
            secondResult = await vm.perform { }
        }

        #expect(firstResult)
        #expect(secondResult == false)
    }

    @MainActor
    @Test func primaryTagsViewModelRejectsCaseInsensitiveDuplicatesAndClearsHintOnEdit() {
        let vm = PrimaryTagsViewModel(type: .warning, placeholder: "Аллергия")

        vm.input = "  Курица  "
        #expect(vm.addTag())
        #expect(vm.tags == ["Курица"])
        #expect(vm.input.isEmpty)
        #expect(!vm.showDuplicateHint)
        #expect(vm.duplicateAttemptCount == 0)

        vm.input = "курица"
        #expect(!vm.addTag())
        #expect(vm.tags == ["Курица"])
        #expect(vm.showDuplicateHint)
        #expect(vm.duplicateAttemptCount == 1)

        vm.removeTag("Курица")
        #expect(!vm.showDuplicateHint)
        #expect(vm.addTag())
        #expect(vm.tags == ["курица"])

        vm.input = "КУРИЦА"
        #expect(!vm.addTag())
        #expect(vm.showDuplicateHint)

        vm.input = "Говядина"
        #expect(!vm.showDuplicateHint)
        #expect(vm.addTag())
        #expect(vm.tags == ["курица", "Говядина"])
    }

    @MainActor
    @Test func loadableStateHandlesCancellationAndUpdateClearsStale() async {
        let loadable = LoadableState<String>()

        await loadable.load(fetch: {
            throw AFError.explicitlyCancelled
        })
        if case .idle = loadable.state {
            // OK: не застрял в .loading и не показал ошибку
        } else {
            Issue.record("Expected .idle after cancellation from empty state")
        }

        await loadable.load(
            cached: { "cached" },
            fetch: { throw URLError(.notConnectedToInternet) }
        )
        #expect(loadable.content == "cached")
        #expect(loadable.phase == .loaded)
        #expect(loadable.isStale)
        #expect(!loadable.isRefreshing)
        #expect((loadable.staleError as? AppError) == .noInternet)

        loadable.update("fresh")
        #expect(loadable.content == "fresh")
        #expect(!loadable.isStale)
        #expect(loadable.staleError == nil)
    }

    @MainActor
    @Test func petProfileViewModelSetsStaleErrorWhenRefreshFailsOverCache() async {
        let pet = PreviewFixtures.petVarya
        let repository = MockPetRepository(
            pets: [pet],
            useCache: true,
            fetchError: AppError.noInternet
        )
        let vm = PetProfileViewModel(petRepository: repository, petId: pet.id)

        await vm.loadIfNeeded()
        #expect(vm.pet?.id == pet.id)
        #expect(vm.loadable.isStale)
        #expect((vm.loadable.staleError as? AppError) == .noInternet)
        #expect(!vm.loadable.isRefreshing)
    }

    @MainActor
    @Test func loadableStateIgnoresStaleOverlappingLoads() async {
        let loadable = LoadableState<String>()

        let firstTask = Task {
            await loadable.load(fetch: {
                try await Task.sleep(for: .milliseconds(120))
                return "older"
            })
        }

        try? await Task.sleep(for: .milliseconds(20))

        await loadable.load(fetch: {
            return "newer"
        })

        await firstTask.value
        #expect(loadable.content == "newer")
    }

    @Test func authValidationRejectsMalformedEmailsAndAcceptsValidOnes() {
        let invalidEmails = [
            "",
            "   ",
            "@.",
            "a b@example.com",
            "foo.bar@",
            "@example.com",
            "user@domain",
            "user@domain..com",
            ".user@example.com",
            "user.@example.com",
            "user@a.b"
        ]

        for email in invalidEmails {
            let validation = AuthValidation(email: email, password: "password123", confirmPassword: "password123")
            #expect(!validation.isEmailValid, "Expected invalid email: \(email)")
        }

        let validEmails = [
            "user@example.com",
            "  first.last+tag@sub.domain.ru  ",
            "test_123@doby.app"
        ]

        for email in validEmails {
            let validation = AuthValidation(email: email, password: "password123", confirmPassword: "password123")
            #expect(validation.isEmailValid, "Expected valid email: \(email)")
        }
    }

    @Test func authValidationSeparatesPasswordLengthFromConfirmation() {
        let validation = AuthValidation(
            email: "user@example.com",
            password: "password123",
            confirmPassword: ""
        )

        #expect(validation.isPasswordLengthValid)
        #expect(!validation.isPasswordConfirmed)
        #expect(!validation.isRegisterPasswordValid)
        #expect(validation.isLoginFormValid)
        #expect(!validation.isRegisterFormValid)
    }

    @Test func settingsFormDataPreservesNilCityId() {
        let userWithoutCity = User(
            uuid: "u-1",
            username: "tester@doby.app",
            firstName: "Иван",
            lastName: nil,
            patronymic: nil,
            phone: nil,
            city: nil,
            bio: nil,
            pets: nil,
            photos: nil
        )
        let formWithoutCity = SettingsFormData(user: userWithoutCity)
        #expect(formWithoutCity.selectedCityId == nil)

        let userWithCity = User(
            uuid: "u-2",
            username: "tester@doby.app",
            firstName: "Иван",
            lastName: nil,
            patronymic: nil,
            phone: nil,
            city: City(id: 5, name: "Москва", translit: "moscow"),
            bio: nil,
            pets: nil,
            photos: nil
        )
        let formWithCity = SettingsFormData(user: userWithCity)
        #expect(formWithCity.selectedCityId == 5)
    }

    @MainActor
    @Test func petAddingValidationEnforcesRequiredFields() {
        let viewModel = PetAddingViewModel(repository: MockPetRepository())

        #expect(viewModel.validateForm(hasPhotos: true) == .invalidName)

        viewModel.form.name = "  Бобик  "
        #expect(viewModel.validateForm(hasPhotos: true) == .invalidBreed)

        viewModel.form.breedName = "Корги"
        viewModel.form.height = 0
        #expect(viewModel.validateForm(hasPhotos: true) == .invalidHeight)

        viewModel.form.height = 30
        viewModel.form.weight = 0
        #expect(viewModel.validateForm(hasPhotos: true) == .invalidWeight)

        viewModel.form.weight = 12
        #expect(viewModel.validateForm(hasPhotos: false) == .missingPhotos)
        #expect(viewModel.validateForm(hasPhotos: true) == nil)
    }

    @Test func petSettingsFormAllowsClearingOptionalTextFields() {
        var form = PetSettingsForm(
            name: "Бобик",
            breedName: "Корги",
            height: 30,
            weight: 12,
            description: "   ",
            dietType: "",
            dietPatterns: "  ",
            dietAdditionalInfo: ""
        )

        let input = form.toUpdateInput()
        #expect(input.name == "Бобик")
        #expect(input.additionalInfo == "")
        #expect(input.dietType == "")
        #expect(input.dietPattern == "")
        #expect(input.dietAdditionalInfo == "")

        form.name = ""
        #expect(form.toUpdateInput().name == nil)
    }

    @MainActor
    @Test func petProfileViewModelPopulatesInfoItemsAfterLoad() async {
        let viewModel = PetProfileViewModel(petRepository: MockPetRepository(), petId: 0)
        #expect(viewModel.infoItems.isEmpty)

        await viewModel.loadIfNeeded()
        #expect(viewModel.infoItems.count == 2)
    }

    @Test func petProfileInfoItemFormatsWeightAndHeight() {
        let weight = PetProfileInfoItem.weight(12)
        #expect(weight.title == "Вес")
        #expect(weight.formattedValue == "12 кг")

        let height = PetProfileInfoItem.height(45)
        #expect(height.title == "Рост")
        #expect(height.formattedValue == "45 см")
    }

    @MainActor
    @Test func profileQRViewModelCachesImageAndGuardsEmptyAvatarURL() {
        let viewModel = ProfileQRViewModel(
            userUUID: "user-42",
            userImageURL: ""
        )

        #expect(viewModel.avatarURL == nil)
        #expect(viewModel.shareURL?.absoluteString == "dobydog://profile/user-42")
        #expect(viewModel.qrImage != nil)
        #expect(viewModel.qrImage === viewModel.qrImage)
    }

    @MainActor
    @Test func appRouterPushPopAndPopToRoot() {
        let router = OrdersRouter()
        #expect(router.path.isEmpty)

        router.push(.orderTypes)
        router.push(.sitters(.walking))
        #expect(router.path.count == 2)

        router.pop()
        #expect(router.path.count == 1)

        router.popToRoot()
        #expect(router.path.isEmpty)

        router.pop()
        #expect(router.path.isEmpty)
    }
}

@Suite("Network, Mappers & DeepLink")
struct NetworkAndDeepLinkTests {
    private struct DateEnvelope: Decodable, Sendable {
        let dt_created: Date
    }

    @Test func decodesISO8601WithAndWithoutFractionalSeconds() throws {
        let decoder = APIClient.makeDecoder()

        let fractionalData = Data(#"{"dt_created": "2026-12-26T02:00:00.123456Z"}"#.utf8)
        let fractionalResult = try decoder.decode(DateEnvelope.self, from: fractionalData)
        #expect(fractionalResult.dt_created.timeIntervalSince1970 > 0)

        let standardData = Data(#"{"dt_created": "2026-12-26T02:00:00Z"}"#.utf8)
        let standardResult = try decoder.decode(DateEnvelope.self, from: standardData)
        #expect(standardResult.dt_created.timeIntervalSince1970 > 0)

        let invalidData = Data(#"{"dt_created": "not-a-date"}"#.utf8)
        #expect(throws: DecodingError.self) {
            _ = try decoder.decode(DateEnvelope.self, from: invalidData)
        }
    }

    @Test func buildsLoginURLRequestWithJSONContentType() throws {
        let endpoint = LoginEndpoint(request: LoginRequest(username: "alice", password: "secret"))
        let urlRequest = try endpoint.asURLRequest()

        #expect(urlRequest.httpMethod == "POST")
        #expect(urlRequest.url?.absoluteString.hasSuffix("/auth/login/") == true)
        #expect(urlRequest.value(forHTTPHeaderField: "Content-Type") == "application/json")
        #expect(urlRequest.httpBody != nil)
    }

    @Test func mapsCityDTOToDomainAndRecord() {
        let dto = CityDTO(id: 7, name: "Казань", translit: "kazan")
        let domain = CityMapper.mapToDomain(from: dto)
        let record = CityMapper.mapToRecord(from: dto)

        #expect(domain.id == 7)
        #expect(domain.name == "Казань")
        #expect(domain.translit == "kazan")
        #expect(record.id == 7)
        #expect(record.name == "Казань")
        #expect(record.translit == "kazan")
    }

    @Test func parsesDeepLinks() throws {
        let validURL = try #require(URL(string: "dobydog://profile/user-uuid-123"))
        #expect(DeepLinkManager.parse(url: validURL) == .profile("user-uuid-123"))

        let wrongScheme = try #require(URL(string: "https://profile/user-uuid-123"))
        #expect(DeepLinkManager.parse(url: wrongScheme) == nil)

        let missingUUID = try #require(URL(string: "dobydog://profile"))
        #expect(DeepLinkManager.parse(url: missingUUID) == nil)

        let unknownHost = try #require(URL(string: "dobydog://unknown/123"))
        #expect(DeepLinkManager.parse(url: unknownHost) == nil)
    }
}

@Suite("GRDB Migrations & Storage")
struct DatabaseAndStorageTests {
    private func makeTestDatabase() throws -> (DatabasePool, URL) {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("doby-tests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let dbURL = dir.appendingPathComponent("test.sqlite")
        let dbPool = try DatabasePool(path: dbURL.path)
        let migrator = MigrationsManager.makeMigrator()
        try migrator.migrate(dbPool)
        return (dbPool, dir)
    }

    @Test func cityStorageRoundtripAndReplacement() async throws {
        let (dbPool, dir) = try makeTestDatabase()
        defer { try? FileManager.default.removeItem(at: dir) }

        let actor = CityStorageActor(dbWriter: dbPool)
        try await actor.replaceAll([
            CityRecord(id: 2, name: "Санкт-Петербург", translit: "spb"),
            CityRecord(id: 1, name: "Москва", translit: "moscow")
        ])

        let firstFetch = try await actor.fetchAll()
        #expect(firstFetch.map(\.id) == [1, 2])

        try await actor.replaceAll([
            CityRecord(id: 3, name: "Казань", translit: "kazan")
        ])

        let secondFetch = try await actor.fetchAll()
        #expect(secondFetch.map(\.id) == [3])
    }

    @Test func userStoragePreservesPhotosAndPetsOnPartialUpdate() async throws {
        let (dbPool, dir) = try makeTestDatabase()
        defer { try? FileManager.default.removeItem(at: dir) }

        let userActor = UserStorageActor(dbWriter: dbPool)
        let uuid = "user-1"

        let fullUser = User(
            uuid: uuid,
            username: "tester",
            firstName: "Иван",
            lastName: "Иванов",
            patronymic: nil,
            phone: nil,
            city: nil,
            bio: "Bio",
            pets: [
                Pet(
                    id: 10,
                    petType: .dog,
                    ownerUUID: uuid,
                    name: "Бобик",
                    age: 3,
                    gender: .male,
                    height: 45,
                    weight: 12,
                    breedName: "Корги",
                    dietType: "Сухой",
                    dietPatterns: "2 раза",
                    warningTags: [],
                    specificTags: [],
                    additionalInfo: "",
                    dietAdditionalInfo: "",
                    photos: []
                )
            ],
            photos: [
                Photo(id: 100, imageURL: "/media/u1.jpg", orderNumber: 0, isMain: true)
            ]
        )

        let fullSnapshot = UserRecordMapper.mapToRecord(from: fullUser)
        #expect(fullSnapshot.user.cityId == nil)

        try await userActor.save(fullSnapshot, syncPhotos: true, syncPets: true)

        let partialUser = User(
            uuid: uuid,
            username: "tester",
            firstName: "Пётр",
            lastName: "Петров",
            patronymic: nil,
            phone: nil,
            city: nil,
            bio: "Updated bio",
            pets: nil,
            photos: nil
        )
        let partialSnapshot = UserRecordMapper.mapToRecord(from: partialUser)
        try await userActor.save(partialSnapshot, syncPhotos: false, syncPets: false)

        let fetched = try #require(try await userActor.fetch(uuid: uuid))
        let roundtripped = UserRecordMapper.mapToDomain(from: fetched)
        #expect(roundtripped.firstName == "Пётр")
        #expect(roundtripped.photos?.count == 1)
        #expect(roundtripped.pets?.count == 1)
    }

    @Test func petStorageSaveUpsertsPhotosAndDeletesCleanly() async throws {
        let (dbPool, dir) = try makeTestDatabase()
        defer { try? FileManager.default.removeItem(at: dir) }

        let ownerUUID = "owner-1"
        let userActor = UserStorageActor(dbWriter: dbPool)
        try await userActor.updateProfile(
            UserRecord(
                uuid: ownerUUID,
                username: "owner",
                firstName: nil,
                lastName: nil,
                patronymic: nil,
                phone: nil,
                cityId: nil,
                bio: nil
            ),
            city: nil
        )

        let petActor = PetStorageActor(dbWriter: dbPool)
        let pet = PetRecord(
            id: 42,
            petType: .dog,
            ownerUuid: ownerUUID,
            name: "Рекс",
            age: 4,
            gender: .male,
            height: 60,
            weight: 28,
            breedName: "Овчарка",
            dietType: "Сухой",
            dietPatterns: "2 раза",
            warningTags: ["аллергия"],
            specificTags: ["активный"],
            additionalInfo: "",
            dietAdditionalInfo: ""
        )
        let photo = PetPhotoRecord(id: 1, petId: 42, imageUrl: "/media/p1.jpg", orderNumber: 0, isMain: true)

        try await petActor.save(pet, with: [photo])
        try await petActor.save(pet, with: [photo])

        let fetched = try #require(try await petActor.fetch(with: 42))
        #expect(fetched.pet.name == "Рекс")
        #expect(fetched.photos.count == 1)

        try await petActor.delete(by: 42)
        let afterDelete = try await petActor.fetch(with: 42)
        #expect(afterDelete == nil)
    }

    @Test func chatStorageSyncAndMessagePersistence() async throws {
        let (dbPool, dir) = try makeTestDatabase()
        defer { try? FileManager.default.removeItem(at: dir) }

        let chatActor = ChatStorageActor(dbWriter: dbPool)
        let now = Date()
        let chat = ChatRecord(id: 1, booking: 99, dtCreated: now, isPinned: false)
        let user = UserRecord(
            uuid: "participant-1",
            username: "alice",
            firstName: "Alice",
            lastName: nil,
            patronymic: nil,
            phone: nil,
            cityId: nil,
            bio: nil
        )
        let message = MessageRecord(
            id: 500,
            chatId: 1,
            senderUUID: "participant-1",
            text: "Привет!",
            originalFileName: nil,
            messageType: .text,
            isRead: false,
            dtCreated: now,
            mediaURL: nil,
            isPinned: false
        )

        try await chatActor.sync(chat: chat, participants: [user], messages: [message])

        let savedMessageCount = try await dbPool.read { db in
            try MessageRecord.filter(MessageRecord.Columns.chatId == 1).fetchCount(db)
        }
        let savedParticipantCount = try await dbPool.read { db in
            try ChatParticipantRecord.filter(ChatParticipantRecord.Columns.chatId == 1).fetchCount(db)
        }

        #expect(savedMessageCount == 1)
        #expect(savedParticipantCount == 1)
    }
}
