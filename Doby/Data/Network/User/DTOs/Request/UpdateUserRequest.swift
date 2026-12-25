import Foundation

nonisolated struct UpdateUserRequest: Codable, Sendable {
    let first_name: String?
    let last_name: String?
    let phone: String?
    let city: Int?
    let bio: String?
}
