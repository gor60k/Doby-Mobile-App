import Foundation

nonisolated struct RegisterRequest: Codable, Sendable {
    let username: String
    let password: String
}
