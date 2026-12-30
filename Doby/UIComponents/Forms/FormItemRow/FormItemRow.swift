import SwiftUI

struct FormItemRow: View {
    let title: String
    let icon: String

    var body: some View {
        HStack(spacing: DSSpacing.sm) {
            ZStack {
                RoundedRectangle.ds(DSRadius.xs)
                    .fill(DSColors.bgGrouped)
                    .frame(width: 32, height: 32)

                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(DSColors.textPrimary)
            }

            Text(title)
                .dsTextStyle(.body, color: DSColors.textPrimary)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(DSColors.textMuted)
        }
        .frame(minHeight: DSSpacing.minTouchTarget)
        .contentShape(Rectangle())
    }
}
