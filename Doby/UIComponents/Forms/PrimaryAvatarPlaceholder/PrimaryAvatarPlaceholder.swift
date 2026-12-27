import SwiftUI

struct PrimaryAvatarPlaceholder: View {
    let icon: String

    var body: some View {
        Circle()
            .fill(DSColors.bgGrouped)
            .overlay {
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(DSColors.textMuted)
            }
    }
}
