import Foundation
import os
import Security

nonisolated enum KeychainTokenKey: String, Sendable {
    case accessToken
    case refreshToken
}

nonisolated enum KeychainError: Error, Equatable, Sendable {
    case unexpectedStatus(OSStatus)
    case invalidData
}

nonisolated protocol KeychainServiceProtocol: Sendable {
    func save(token: String, for key: KeychainTokenKey) async throws
    func getToken(for key: KeychainTokenKey) async throws -> String?
    func deleteToken(for key: KeychainTokenKey) async throws
}

actor KeychainService: KeychainServiceProtocol {
    typealias TokenKey = KeychainTokenKey

    private let service: String
    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "com.doby.app",
        category: "auth"
    )

    init(service: String = Bundle.main.bundleIdentifier ?? "com.doby.app") {
        self.service = service
    }

    func save(token: String, for key: TokenKey) throws {
        let data = Data(token.utf8)

        let baseQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key.rawValue
        ]

        let attributesToUpdate: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]

        let updateStatus = SecItemUpdate(baseQuery as CFDictionary, attributesToUpdate as CFDictionary)

        if updateStatus == errSecSuccess {
            return
        }

        if updateStatus == errSecItemNotFound {
            var addQuery = baseQuery
            addQuery[kSecValueData as String] = data
            addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly

            let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
            if addStatus == errSecSuccess {
                return
            }

            logger.error(
                "Keychain add failed for \(key.rawValue, privacy: .public): status=\(addStatus, privacy: .public)"
            )
            throw KeychainError.unexpectedStatus(addStatus)
        }

        logger.error(
            "Keychain update failed for \(key.rawValue, privacy: .public): status=\(updateStatus, privacy: .public)"
        )
        throw KeychainError.unexpectedStatus(updateStatus)
    }

    func getToken(for key: TokenKey) throws -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key.rawValue,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var data: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &data)

        if status == errSecItemNotFound {
            return nil
        }

        guard status == errSecSuccess else {
            logger.error(
                "Keychain read failed for \(key.rawValue, privacy: .public): status=\(status, privacy: .public)"
            )
            throw KeychainError.unexpectedStatus(status)
        }

        guard let tokenData = data as? Data,
              let token = String(data: tokenData, encoding: .utf8) else {
            logger.error("Keychain data decoding failed for \(key.rawValue, privacy: .public)")
            throw KeychainError.invalidData
        }

        return token
    }

    func deleteToken(for key: TokenKey) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key.rawValue
        ]

        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            logger.error(
                "Keychain delete failed for \(key.rawValue, privacy: .public): status=\(status, privacy: .public)"
            )
            throw KeychainError.unexpectedStatus(status)
        }
    }
}
