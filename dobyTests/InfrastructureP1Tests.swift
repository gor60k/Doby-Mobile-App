import Foundation
import GRDB
import Security
import Testing
@testable import Doby

@Suite("DatabaseManager & Migrations v6")
struct DatabaseManagerTests {
    @MainActor
    @Test func excludesFromBackupAndRecoversCorruptedDatabaseFile() async throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("doby-dbmanager-tests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let dbURL = dir.appendingPathComponent("corrupted.sqlite")
        try Data("not a valid sqlite database".utf8).write(to: dbURL)

        let dbWriter = DatabaseManager.makeDatabase(at: dbURL)

        let dirValues = try dir.resourceValues(forKeys: [.isExcludedFromBackupKey])
        let fileValues = try dbURL.resourceValues(forKeys: [.isExcludedFromBackupKey])
        #expect(dirValues.isExcludedFromBackup == true)
        #expect(fileValues.isExcludedFromBackup == true)

        try await dbWriter.write { db in
            try CityRecord(id: 1, name: "Москва", translit: "moscow").save(db)
        }

        let cities = try await dbWriter.read { db in
            try CityRecord.fetchAll(db)
        }
        #expect(cities.count == 1)
        #expect(cities.first?.name == "Москва")
    }

    @MainActor
    @Test func v6MigrationCreatesIndexesAndNormalizesNullValues() async throws {
        let queue = try DatabaseQueue(configuration: DatabaseManager.makeConfiguration())
        let migrator = MigrationsManager.makeMigrator()

        try migrator.migrate(queue, upTo: "v5_fix_chat_schema_and_indexes")

        try await queue.write { db in
            try db.execute(sql: "INSERT INTO cities (id, name, translit) VALUES (1, NULL, NULL)")
            try db.execute(
                sql: "INSERT INTO users (uuid, username, city_id) VALUES ('u-1', 'tester', 1)"
            )
            try db.execute(
                sql: "INSERT INTO user_photos (id, user_uuid, image_url, order_number, is_main) VALUES (10, 'u-1', '/u.jpg', 0, NULL)"
            )
            try db.execute(
                sql: """
                INSERT INTO pets (
                    id, owner_uuid, pet_type, name, age, gender, height, weight,
                    breed_name, diet_type, diet_patterns, diet_additional_info,
                    warning_tags, specific_tags, additional_info
                ) VALUES (
                    20, 'u-1', 'dog', 'Бобик', 3, 'male', 40, 12,
                    'Корги', '', '', '', '[]', '[]', NULL
                )
                """
            )
            try db.execute(
                sql: "INSERT INTO pet_photos (id, pet_id, image_url, order_number, is_main) VALUES (30, 20, '/p.jpg', 0, NULL)"
            )
        }

        try migrator.migrate(queue)

        try await queue.read { db in
            let userIndexes = try db.indexes(on: UserRecord.databaseTableName).map(\.name)
            let messageIndexes = try db.indexes(on: MessageRecord.databaseTableName).map(\.name)
            #expect(userIndexes.contains("idx_users_city_id"))
            #expect(messageIndexes.contains("idx_messages_sender_uuid"))

            let city = try #require(try CityRecord.fetchOne(db, key: 1))
            #expect(city.name == "")
            #expect(city.translit == "")

            let userPhoto = try #require(try UserPhotoRecord.fetchOne(db, key: 10))
            #expect(userPhoto.isMain == false)

            let pet = try #require(try PetRecord.fetchOne(db, key: 20))
            #expect(pet.additionalInfo == "")

            let petPhoto = try #require(try PetPhotoRecord.fetchOne(db, key: 30))
            #expect(petPhoto.isMain == false)
        }
    }

    @MainActor
    @Test func clearUserDataDeletesAllUserTablesAndPreservesCities() async throws {
        let dbWriter = try DatabaseManager.makeInMemoryDatabase()
        let now = Date()

        try await dbWriter.write { db in
            try CityRecord(id: 1, name: "Москва", translit: "moscow").save(db)
            try UserRecord(
                uuid: "u-1",
                username: "alice",
                firstName: "Alice",
                lastName: nil,
                patronymic: nil,
                phone: "+79990001122",
                cityId: 1,
                bio: "Bio"
            ).save(db)
            try UserPhotoRecord(id: 1, userUuid: "u-1", imageUrl: "/u.jpg", orderNumber: 0, isMain: true).save(db)
            try PetRecord(
                id: 10,
                petType: .dog,
                ownerUuid: "u-1",
                name: "Рекс",
                age: 2,
                gender: .male,
                height: 50,
                weight: 20,
                breedName: "Овчарка",
                dietType: "",
                dietPatterns: "",
                warningTags: [],
                specificTags: [],
                additionalInfo: "",
                dietAdditionalInfo: ""
            ).save(db)
            try PetPhotoRecord(id: 2, petId: 10, imageUrl: "/p.jpg", orderNumber: 0, isMain: true).save(db)
            try ChatRecord(id: 100, booking: 5, dtCreated: now, isPinned: false).save(db)
            try ChatParticipantRecord(chatId: 100, userUUID: "u-1").save(db)
            try MessageRecord(
                id: 1000,
                chatId: 100,
                senderUUID: "u-1",
                text: "Привет",
                originalFileName: nil,
                messageType: .text,
                isRead: false,
                dtCreated: now,
                mediaURL: nil,
                isPinned: false
            ).save(db)
        }

        try await DatabaseManager.clearUserData(in: dbWriter)

        let counts = try await dbWriter.read { db in
            (
                cities: try CityRecord.fetchCount(db),
                users: try UserRecord.fetchCount(db),
                userPhotos: try UserPhotoRecord.fetchCount(db),
                pets: try PetRecord.fetchCount(db),
                petPhotos: try PetPhotoRecord.fetchCount(db),
                chats: try ChatRecord.fetchCount(db),
                participants: try ChatParticipantRecord.fetchCount(db),
                messages: try MessageRecord.fetchCount(db)
            )
        }

        #expect(counts.cities == 1)
        #expect(counts.users == 0)
        #expect(counts.userPhotos == 0)
        #expect(counts.pets == 0)
        #expect(counts.petPhotos == 0)
        #expect(counts.chats == 0)
        #expect(counts.participants == 0)
        #expect(counts.messages == 0)
    }
}

@Suite("SessionService & Keychain Reconciliation")
struct SessionReconciliationTests {
    private actor CallCounter {
        private(set) var count = 0

        func increment() {
            count += 1
        }
    }

    @MainActor
    @Test func clearsOrphanedKeychainTokensWhenUnauthenticated() async {
        let session = SessionService(
            isRegistered: false,
            isAuthenticated: false,
            currentUserUUID: nil,
            defaults: nil
        )
        let keychain = MockKeychainService(initialTokens: [
            .accessToken: "orphan-access",
            .refreshToken: "orphan-refresh"
        ])
        let missingCounter = CallCounter()

        await session.reconcileWithKeychain(keychain) {
            await missingCounter.increment()
        }

        #expect(await keychain.token(for: .accessToken) == nil)
        #expect(await keychain.token(for: .refreshToken) == nil)
        #expect(await missingCounter.count == 0)
        #expect(!session.isAuthenticated)
    }

    @MainActor
    @Test func clearsSessionWhenAuthenticatedWithoutTokensInKeychain() async {
        let session = SessionService(
            isRegistered: true,
            isAuthenticated: true,
            currentUserUUID: "restored-user",
            defaults: nil
        )
        let keychain = MockKeychainService()
        let missingCounter = CallCounter()

        await session.reconcileWithKeychain(keychain) {
            await missingCounter.increment()
        }

        #expect(await missingCounter.count == 1)
        #expect(!session.isAuthenticated)
        #expect(session.currentUserUUID == nil)
    }

    @MainActor
    @Test func preservesSessionOnKeychainSystemError() async {
        let session = SessionService(
            isRegistered: true,
            isAuthenticated: true,
            currentUserUUID: "locked-user",
            defaults: nil
        )
        let keychain = MockKeychainService(initialTokens: [.refreshToken: "valid-refresh"])
        await keychain.setErrors(getError: KeychainError.unexpectedStatus(errSecInteractionNotAllowed))
        let missingCounter = CallCounter()

        await session.reconcileWithKeychain(keychain) {
            await missingCounter.increment()
        }

        #expect(await missingCounter.count == 0)
        #expect(session.isAuthenticated)
        #expect(session.currentUserUUID == "locked-user")
    }

    @MainActor
    @Test func doesNotClearSessionIfUserLogsInDuringReconciliation() async {
        let session = SessionService(
            isRegistered: true,
            isAuthenticated: true,
            currentUserUUID: "old-user",
            defaults: nil
        )
        let keychain = MockKeychainService()

        await session.reconcileWithKeychain(keychain) {
            await MainActor.run {
                session.start(userUUID: "new-user")
            }
        }

        #expect(session.isAuthenticated)
        #expect(session.currentUserUUID == "new-user")
    }

    @MainActor
    @Test func persistsStartAndClearToUserDefaults() throws {
        let suiteName = "doby.tests.session.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let session = SessionService(
            isRegistered: false,
            isAuthenticated: false,
            currentUserUUID: nil,
            defaults: defaults
        )

        session.start(userUUID: "user-abc")
        #expect(session.isRegistered)
        #expect(session.isAuthenticated)
        #expect(session.currentUserUUID == "user-abc")
        #expect(defaults.bool(forKey: "isRegistered"))
        #expect(defaults.bool(forKey: "isAuthenticated"))
        #expect(defaults.string(forKey: "isCurrentUserUUID") == "user-abc")

        session.clear()
        #expect(session.isRegistered)
        #expect(!session.isAuthenticated)
        #expect(session.currentUserUUID == nil)
        #expect(!defaults.bool(forKey: "isAuthenticated"))
        #expect(defaults.string(forKey: "isCurrentUserUUID") == nil)
    }
}

@Suite("Storage P1 Improvements")
struct StorageP1Tests {
    @MainActor
    private func waitUntil(
        timeout: Duration = .seconds(2),
        condition: @MainActor () -> Bool
    ) async -> Bool {
        let clock = ContinuousClock()
        let deadline = clock.now + timeout
        while !condition() {
            if clock.now >= deadline {
                return false
            }
            try? await Task.sleep(for: .milliseconds(10))
        }
        return true
    }

    private func makePet(id: Int, ownerUUID: String, name: String) -> Pet {
        Pet(
            id: id,
            petType: .dog,
            ownerUUID: ownerUUID,
            name: name,
            age: 3,
            gender: .male,
            height: 40,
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
    }

    @MainActor
    @Test func petStorageOrdersDeterministicallyPatchesTransactionallyAndNormalizesEmptyCache() async throws {
        let dbWriter = try DatabaseManager.makeInMemoryDatabase()
        let ownerUUID = "owner-p1"

        try await dbWriter.write { db in
            try UserRecord(
                uuid: ownerUUID,
                username: "owner",
                firstName: nil,
                lastName: nil,
                patronymic: nil,
                phone: nil,
                cityId: nil,
                bio: nil
            ).save(db)
        }

        let petActor = PetStorageActor(dbWriter: dbWriter)
        let petStorage = PetStorage(actor: petActor)
        defer { petStorage.stop() }

        petStorage.start(ownerUUID: ownerUUID)
        let initialObserved = await waitUntil { petStorage.pets != nil }
        #expect(initialObserved)

        // Пустой кэш в памяти должен возвращать nil, как и SQLite fallback.
        #expect(await petStorage.cachedPets(ownerUUID: ownerUUID) == nil)

        try await petStorage.set([
            makePet(id: 30, ownerUUID: ownerUUID, name: "Третий"),
            makePet(id: 10, ownerUUID: ownerUUID, name: "Первый"),
            makePet(id: 20, ownerUUID: ownerUUID, name: "Второй")
        ], ownerUUID: ownerUUID)

        let fetched = try await petActor.fetchAll(ownerUUID: ownerUUID)
        #expect(fetched.map(\.pet.id) == [10, 20, 30])

        try await petStorage.patch(with: 10) { pet in
            pet.photos = [
                Photo(id: 77, imageURL: "/media/new.jpg", orderNumber: 0, isMain: true)
            ]
        }

        let patched = try #require(try await petStorage.pet(id: 10))
        #expect(patched.name == "Первый")
        #expect(patched.photos.count == 1)
        #expect(patched.photos.first?.id == 77)
    }

    @MainActor
    @Test func chatStorageSyncPreservesExistingUserFieldsAndClearsCleanly() async throws {
        let dbWriter = try DatabaseManager.makeInMemoryDatabase()
        let now = Date()

        try await dbWriter.write { db in
            try CityRecord(id: 5, name: "Москва", translit: "moscow").save(db)
            try UserRecord(
                uuid: "current-user",
                username: "alice",
                firstName: "Алиса",
                lastName: "Иванова",
                patronymic: "Петровна",
                phone: "+79991112233",
                cityId: 5,
                bio: "Подробное био"
            ).save(db)
        }

        let chatActor = ChatStorageActor(dbWriter: dbWriter)
        let chatStorage = ChatStorage(actor: chatActor)

        let partialParticipant = UserRecord(
            uuid: "current-user",
            username: "alice",
            firstName: "Алиса",
            lastName: nil,
            patronymic: nil,
            phone: nil,
            cityId: nil,
            bio: nil
        )
        let chat = ChatRecord(id: 1, booking: nil, dtCreated: now, isPinned: false)
        let message = MessageRecord(
            id: 10,
            chatId: 1,
            senderUUID: "current-user",
            text: "Привет!",
            originalFileName: nil,
            messageType: .text,
            isRead: false,
            dtCreated: now,
            mediaURL: nil,
            isPinned: false
        )

        try await chatActor.sync(chat: chat, participants: [partialParticipant], messages: [message])

        let savedUser = try #require(try await dbWriter.read { db in
            try UserRecord.fetchOne(db, key: "current-user")
        })
        #expect(savedUser.phone == "+79991112233")
        #expect(savedUser.bio == "Подробное био")
        #expect(savedUser.cityId == 5)
        #expect(savedUser.lastName == "Иванова")

        chatStorage.start(chatID: 1)
        let observed = await waitUntil {
            chatStorage.chats.count == 1
                && chatStorage.messages.count == 1
                && chatStorage.participants.count == 1
        }
        #expect(observed)
        #expect(chatStorage.chats.count == 1)
        #expect(chatStorage.messages.count == 1)
        #expect(chatStorage.participants.count == 1)

        chatStorage.stop()
        #expect(chatStorage.chats.isEmpty)
        #expect(chatStorage.messages.isEmpty)
        #expect(chatStorage.participants.isEmpty)

        try await chatStorage.clear()
        let remainingChats = try await dbWriter.read { db in
            try ChatRecord.fetchCount(db)
        }
        let remainingMessages = try await dbWriter.read { db in
            try MessageRecord.fetchCount(db)
        }
        #expect(remainingChats == 0)
        #expect(remainingMessages == 0)
    }

    @MainActor
    @Test func chatStorageDeallocatesWithoutRetainCycle() async throws {
        let dbWriter = try DatabaseManager.makeInMemoryDatabase()
        let chatActor = ChatStorageActor(dbWriter: dbWriter)

        weak var weakStorage: ChatStorage?
        do {
            let storage = ChatStorage(actor: chatActor)
            weakStorage = storage
            storage.start(chatID: 1)
            try await Task.sleep(for: .milliseconds(20))
        }

        let deallocated = await waitUntil { weakStorage == nil }
        #expect(deallocated)
    }
}
