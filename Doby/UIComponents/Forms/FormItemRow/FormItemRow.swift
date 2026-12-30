import SwiftUI

struct FormItemRow: View {
    let title: String
    let icon: DSIcon

    var body: some View {
        HStack(spacing: DSSpacing.sm) {
            ZStack {
                RoundedRectangle.ds(DSRadius.xs)
                    .fill(DSColors.bgGrouped)
                    .frame(width: 32, height: 32)

                DSIconView(icon, size: 18)
                    .foregroundStyle(DSColors.textPrimary)
            }

            Text(title)
                .dsTextStyle(.body, color: DSColors.textPrimary)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(DSColors.textMuted)
        }
        .frame(minHeight: DSSpacing.minTouchTarget)
        .contentShape(Rectangle())
    }
}
