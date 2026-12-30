import SwiftUI

struct PetProfileDietView: View {
    let dietType: String
    let dietPatterns: String
    let dietAdditionalInfo: String

    var body: some View {
        DSInsetGroupedCard {
            dietRow(
                title: "Тип питания",
                value: dietType
            )

            DSListDivider(insetLeading: DSSpacing.md)

            dietRow(
                title: "Режим кормления",
                value: dietPatterns
            )

            DSListDivider(insetLeading: DSSpacing.md)

            dietRow(
                title: "Дополнительная информация",
                value: dietAdditionalInfo
            )
        }
    }

    @ViewBuilder
    private func dietRow(title: String, value: String) -> some View {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)

        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            Text(title)
                .dsTextStyle(.caption1, color: DSColors.textMuted)

            Text(trimmed.isEmpty ? "Не указано" : trimmed)
                .dsTextStyle(.body, color: trimmed.isEmpty ? DSColors.textMuted : DSColors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DSSpacing.md)
    }
}
