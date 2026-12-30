import SwiftUI

struct PetProfileDietView: View {
    let dietType: String
    let dietPatterns: String
    let dietAdditionalInfo: String

    var body: some View {
        DSInsetGroupedCard {
            dietRow(
                title: "Тип питания",
                icon: "fork.knife",
                value: dietType
            )

            DSListDivider(insetLeading: 60)

            dietRow(
                title: "Режим кормления",
                icon: "leaf",
                value: dietPatterns
            )

            DSListDivider(insetLeading: 60)

            dietRow(
                title: "Дополнительная информация",
                icon: "info.circle",
                value: dietAdditionalInfo
            )
        }
    }

    @ViewBuilder
    private func dietRow(title: String, icon: String, value: String) -> some View {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)

        HStack(alignment: .top, spacing: DSSpacing.sm) {
            ZStack {
                RoundedRectangle.ds(DSRadius.xs)
                    .fill(DSColors.bgGrouped)
                    .frame(width: 32, height: 32)

                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(DSColors.textPrimary)
            }

            VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                Text(title)
                    .dsTextStyle(.caption1, color: DSColors.textMuted)

                Text(trimmed.isEmpty ? "Не указано" : trimmed)
                    .dsTextStyle(.body, color: trimmed.isEmpty ? DSColors.textMuted : DSColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(DSSpacing.md)
    }
}
