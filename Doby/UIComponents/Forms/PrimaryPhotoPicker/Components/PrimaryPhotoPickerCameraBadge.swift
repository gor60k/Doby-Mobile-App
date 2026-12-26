import SwiftUI

struct PrimaryPhotoPickerCameraBadge: View {
    @Environment(PrimaryColorService.self) private var primaryColorService

    var body: some View {
        ZStack {
            Circle()
                .fill(primaryColorService.primaryColor.color)
                .frame(width: 28, height: 28)

            Image(systemName: "camera.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
        }
    }
}
