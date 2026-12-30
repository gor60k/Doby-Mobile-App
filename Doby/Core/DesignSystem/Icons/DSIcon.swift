import SwiftUI

/// Централизованный набор кастомных векторных иконок «Pebble Line» из `Assets.xcassets/Icons`.
/// Все ассеты рендерятся в режиме `template` и автоматически адаптируются к светлой/тёмной теме и акцентной палитре.
enum DSIcon: String, CaseIterable, Sendable, Hashable {
    // MARK: - Navigation & Tab Bar

    case tabPets = "ds-tab-pets"
    case tabOrders = "ds-tab-orders"
    case tabChat = "ds-tab-chat"
    case tabProfile = "ds-tab-profile"

    // MARK: - Pet Profile

    case petAbout = "ds-pet-about"
    case petTraits = "ds-pet-traits"
    case petCareNote = "ds-pet-care-note"
    case petNutrition = "ds-pet-nutrition"
    case petGenderMale = "ds-pet-gender-male"
    case petGenderFemale = "ds-pet-gender-female"

    // MARK: - User Profile & QR

    case profileAbout = "ds-profile-about"
    case profileHistory = "ds-profile-history"
    case qrCode = "ds-qr-code"
    case qrScan = "ds-qr-scan"
    case actionShare = "ds-action-share"
    case actionEdit = "ds-action-edit"
    case actionTrash = "ds-action-trash"

    // MARK: - Orders & Sitters

    case serviceBoarding = "ds-service-boarding"
    case serviceWalking = "ds-service-walking"
    case serviceNanny = "ds-service-nanny"
    case sitterVerified = "ds-sitter-verified"
    case ratingStar = "ds-rating-star"
    case ratingStarFilled = "ds-rating-star-filled"

    // MARK: - Settings & Media

    case settingsGear = "ds-settings-gear"
    case settingsAppearance = "ds-settings-appearance"
    case settingsSecurity = "ds-settings-security"
    case settingsNotifications = "ds-settings-notifications"
    case cameraPhoto = "ds-camera-photo"

    // MARK: - Auth & Chat

    case authTelegram = "ds-auth-telegram"
    case eye = "ds-eye"
    case eyeOff = "ds-eye-off"
    case chatAttach = "ds-chat-attach"
    case chatMic = "ds-chat-mic"
    case chatPhoto = "ds-chat-photo"
    case chatDoc = "ds-chat-doc"

    // MARK: - Helpers

    var assetName: String { rawValue }

    var image: Image {
        Image(decorative: rawValue)
            .renderingMode(.template)
    }
}

/// Унифицированный SwiftUI-рендерер векторной иконки `DSIcon`.
/// По умолчанию рендерится как декоративная (`Image(decorative:)`), чтобы VoiceOver не озвучивал имя ассета;
/// для смысловых иконок без текстовой подписи передайте `accessibilityLabel`.
struct DSIconView: View {
    let icon: DSIcon
    let size: CGFloat
    let accessibilityLabel: String?

    init(_ icon: DSIcon, size: CGFloat = 20, accessibilityLabel: String? = nil) {
        self.icon = icon
        self.size = size
        self.accessibilityLabel = accessibilityLabel
    }

    var body: some View {
        if let accessibilityLabel {
            Image(icon.assetName)
                .renderingMode(.template)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: size, height: size)
                .accessibilityLabel(accessibilityLabel)
        } else {
            Image(decorative: icon.assetName)
                .renderingMode(.template)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: size, height: size)
        }
    }
}

#Preview("Pebble Line Icons") {
    let columns = [GridItem(.adaptive(minimum: 56), spacing: DSSpacing.sm)]

    ScrollView {
        LazyVGrid(columns: columns, spacing: DSSpacing.sm) {
            ForEach(DSIcon.allCases, id: \.self) { icon in
                DSIconView(icon, size: 24)
                    .foregroundStyle(DSColors.textPrimary)
                    .frame(width: 52, height: 52)
                    .background(
                        RoundedRectangle.ds(DSRadius.sm)
                            .fill(DSColors.bgSurface)
                    )
            }
        }
        .padding(DSSpacing.md)
    }
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
