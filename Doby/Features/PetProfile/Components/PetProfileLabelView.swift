import SwiftUI

struct PetProfileLabelView: View {
    @Environment(\.dsPalette) private var palette

    let name: String
    let species: String
    let age: Int
    let gender: PetGender

    var body: some View {
        DSFrostedHeroCard {
            VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                Text(name)
                    .dsTextStyle(.title2, color: DSColors.textPrimary)
                    .lineLimit(1)

                Text("\(species) · \(age.yearsString)")
                    .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                    .monospacedDigit()
                    .lineLimit(1)
            }
        } trailing: {
            Text(gender == .male ? "♂" : "♀")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(palette.onPrimary)
                .frame(width: 40, height: 40)
                .background(
                    RoundedRectangle.ds(DSRadius.sm)
                        .fill(palette.primary)
                )
                .accessibilityLabel(gender.displayName)
        }
        .padding(.horizontal, DSSpacing.screenHorizontal)
        .offset(y: -28)
        .zIndex(1)
    }
}
