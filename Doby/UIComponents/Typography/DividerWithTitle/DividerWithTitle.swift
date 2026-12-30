import SwiftUI

struct DividerWithTitle: View {
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            Text(title)
                .dsTextStyle(.title3, color: DSColors.textPrimary)

            Rectangle()
                .fill(DSColors.borderHairline)
                .frame(height: 1)
        }
    }
}
