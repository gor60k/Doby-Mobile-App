import Foundation
import PhotosUI
import SwiftUI

struct SettingsContentActions {
    var uploadPhotos: ([PhotosPickerItem]) async -> Void
    var deletePhoto: (Int) async -> Void
    var openAppearance: () -> Void
    var openPrivacy: () -> Void
    var openNotifications: () -> Void
    var logout: () -> Void
}
