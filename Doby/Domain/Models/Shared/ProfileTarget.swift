import SwiftUI

enum ProfileTarget: Equatable {
    case currentUser
    case user(uuid: String)
    
    var isCurrentUser: Bool {
        if case .currentUser = self { return true }
        return false
    }
}

private struct UserTargetKey: EnvironmentKey {
    static let defaultValue: ProfileTarget = .currentUser
}

extension EnvironmentValues {
    var userTarget: ProfileTarget {
        get { self[UserTargetKey.self] }
        set { self[UserTargetKey.self] = newValue }
    }
}
