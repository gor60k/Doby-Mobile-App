import Foundation

nonisolated enum ProfileTarget: Equatable, Sendable {
    case currentUser
    case user(uuid: String)

    var isCurrentUser: Bool {
        if case .currentUser = self { return true }
        return false
    }
}
