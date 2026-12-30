import SwiftUI

struct PrimaryFormSectionHeader: View {
    @Environment(\.dsPalette) private var palette

    let title: String
    var isRequired: Bool = false

    var body: some View {
        HStack(spacing: DSSpacing.xxs) {
            Text(title)
                .dsTextStyle(.footnote, color: DSColors.textSecondary)

            if isRequired {
                Text("*")
                    .dsTextStyle(.footnote, color: palette.ink)
                    .accessibilityHidden(true)
            }
        }
    }
}
