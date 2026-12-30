import SwiftUI

struct ProfileQRAvatarView: View {
    let avatarURL: URL?

    var body: some View {
        DSRemoteImage(url: avatarURL) {
            PrimaryAvatarPlaceholder(icon: .tabProfile)
        } fallback: {
            PrimaryAvatarPlaceholder(icon: .tabProfile)
        }
        .frame(width: 80, height: 80)
        .clipShape(Circle())
        .overlay(
            Circle()
                .stroke(DSColors.bgSurface, lineWidth: 4)
        )
        .overlay(
            Circle()
                .stroke(DSColors.borderHairline, lineWidth: 1)
        )
    }
}
