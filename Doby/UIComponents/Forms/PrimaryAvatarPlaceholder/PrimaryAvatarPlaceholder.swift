import SwiftUI

struct PrimaryAvatarPlaceholder: View {
    let icon: DSIcon

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let iconSize = max(18, min(40, side * 0.44))

            Circle()
                .fill(DSColors.bgGrouped)
                .overlay {
                    DSIconView(icon, size: iconSize)
                        .foregroundStyle(DSColors.textMuted)
                }
        }
    }
}
