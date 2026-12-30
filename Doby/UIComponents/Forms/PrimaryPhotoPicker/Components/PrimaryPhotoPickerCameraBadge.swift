import SwiftUI

struct PrimaryPhotoPickerCameraBadge: View {
    @Environment(\.dsPalette) private var palette

    var body: some View {
        ZStack {
            Circle()
                .fill(palette.primary)
                .frame(width: 30, height: 30)
                .overlay(
                    Circle()
                        .stroke(DSColors.bgSurface, lineWidth: 2)
                )

            DSIconView(.cameraPhoto, size: 18)
                .foregroundStyle(palette.onPrimary)
        }
    }
}
