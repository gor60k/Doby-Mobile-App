import SwiftUI

struct PrimaryPhotoPickerAvatar: View {

    let selectedPhotoImage: UIImage?
    let currentPhotoURL: URL?
    let placeholderIcon: DSIcon

    var body: some View {
        Group {
            if let selectedPhotoImage {
                Image(uiImage: selectedPhotoImage)
                    .resizable()
                    .scaledToFill()
            } else {
                DSRemoteImage(url: currentPhotoURL) {
                    PrimaryAvatarPlaceholder(icon: placeholderIcon)
                } fallback: {
                    PrimaryAvatarPlaceholder(icon: placeholderIcon)
                }
            }
        }
        .frame(width: 100, height: 100)
        .clipShape(Circle())
    }
}
