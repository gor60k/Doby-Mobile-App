import Foundation

actor MockKeychainService: KeychainServiceProtocol {
    private var storage: [KeychainTokenKey: String]
    private var getError: Error?
    private var saveError: Error?
    private var saveErrorsByKey: [KeychainTokenKey: Error] = [:]
    private var deleteError: Error?

    private(set) var saveCallCount = 0
    private(set) var deleteCallCount = 0

    init(initialTokens: [KeychainTokenKey: String] = [:]) {
        self.storage = initialTokens
    }

    func setErrors(
        getError: Error? = nil,
        saveError: Error? = nil,
        saveErrorsByKey: [KeychainTokenKey: Error] = [:],
        deleteError: Error? = nil
    ) {
        self.getError = getError
        self.saveError = saveError
        self.saveErrorsByKey = saveErrorsByKey
        self.deleteError = deleteError
    }

    func save(token: String, for key: KeychainTokenKey) throws {
        saveCallCount += 1
        if let keyError = saveErrorsByKey[key] {
            throw keyError
        }
        if let saveError {
            throw saveError
        }
        storage[key] = token
    }

    func getToken(for key: KeychainTokenKey) throws -> String? {
        if let getError {
            throw getError
        }
        return storage[key]
    }

    func deleteToken(for key: KeychainTokenKey) throws {
        deleteCallCount += 1
        if let deleteError {
            throw deleteError
        }
        storage.removeValue(forKey: key)
    }

    func token(for key: KeychainTokenKey) -> String? {
        storage[key]
    }
}
