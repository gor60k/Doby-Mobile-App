import SwiftUI

private struct UserTargetKey: EnvironmentKey {
    static let defaultValue: ProfileTarget = .currentUser
}

extension EnvironmentValues {
    var userTarget: ProfileTarget {
        get { self[UserTargetKey.self] }
        set { self[UserTargetKey.self] = newValue }
    }
}
