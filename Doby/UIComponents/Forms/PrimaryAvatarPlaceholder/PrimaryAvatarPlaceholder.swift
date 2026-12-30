import SwiftUI

struct PrimaryAvatarPlaceholder: View {
    let icon: String

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let iconSize = max(16, min(36, side * 0.42))

            Circle()
                .fill(DSColors.bgGrouped)
                .overlay {
                    Image(systemName: icon)
                        .font(.system(size: iconSize, weight: .medium))
                        .foregroundStyle(DSColors.textMuted)
                }
        }
    }
}
