import SwiftUI
import Kingfisher

struct ProfileQRAvatarView: View {
    let avatarURL: URL?

    var body: some View {
        Group {
            if let avatarURL {
                KFImage(avatarURL)
                    .placeholder {
                        PrimaryAvatarPlaceholder(icon: "person.fill")
                    }
                    .resizable()
                    .scaledToFill()
            } else {
                PrimaryAvatarPlaceholder(icon: "person.fill")
            }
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
