import SwiftUI

struct AuthHeaderView: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            Text(title)
                .dsTextStyle(.display, color: DSColors.textPrimary)

            Text(subtitle)
                .dsTextStyle(.subheadline, color: DSColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, DSSpacing.xl)
    }
}
