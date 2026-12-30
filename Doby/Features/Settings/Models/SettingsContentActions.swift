import Foundation

struct SettingsContentActions {
    var uploadPhoto: (Data) async -> Void
    var openAppearance: () -> Void
    var openPrivacy: () -> Void
    var openNotifications: () -> Void
    var logout: () -> Void
}
