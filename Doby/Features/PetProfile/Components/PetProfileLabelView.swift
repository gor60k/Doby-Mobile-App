import SwiftUI

struct PetProfileLabelView: View {
    @Environment(\.dsPalette) private var palette

    let name: String
    let species: String
    let age: Int
    let gender: PetGender
    let isCompact: Bool

    init(
        name: String,
        species: String,
        age: Int,
        gender: PetGender,
        isCompact: Bool = false
    ) {
        self.name = name
        self.species = species
        self.age = age
        self.gender = gender
        self.isCompact = isCompact
    }

    var body: some View {
        let badgeSize: CGFloat = isCompact ? 36 : 40
        let iconSize: CGFloat = isCompact ? 16 : 18

        DSFrostedHeroCard(isCompact: isCompact) {
            VStack(alignment: .leading, spacing: isCompact ? 2 : DSSpacing.xxs) {
                Text(name)
                    .dsTextStyle(isCompact ? .headline : .title2, color: DSColors.textPrimary)
                    .lineLimit(1)

                Text("\(species) · \(age.yearsString)")
                    .dsTextStyle(isCompact ? .caption1 : .subheadline, color: DSColors.textSecondary)
                    .monospacedDigit()
                    .lineLimit(1)
            }
        } trailing: {
            Text(gender == .male ? "♂" : "♀")
                .font(.system(size: iconSize, weight: .semibold))
                .foregroundStyle(palette.onPrimary)
                .frame(width: badgeSize, height: badgeSize)
                .background(
                    RoundedRectangle.ds(DSRadius.sm)
                        .fill(palette.primary)
                )
                .accessibilityLabel(gender.displayName)
        }
        .animation(DSMotion.standard, value: isCompact)
    }
}
