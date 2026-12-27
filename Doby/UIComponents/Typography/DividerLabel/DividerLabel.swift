import SwiftUI

struct DividerLabel: View {
    let label: String

    var body: some View {
        HStack(spacing: DSSpacing.sm) {
            Rectangle()
                .fill(DSColors.borderHairline)
                .frame(height: 1)

            Text(label)
                .dsTextStyle(.footnote, color: DSColors.textMuted)

            Rectangle()
                .fill(DSColors.borderHairline)
                .frame(height: 1)
        }
    }
}
