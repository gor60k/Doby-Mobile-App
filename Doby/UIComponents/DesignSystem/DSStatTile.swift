import SwiftUI

/// Плитка метрики питомца (`Pet Stat Tile` из Figma: `WarmTint` / `Neutral`).
struct DSStatTile: View {
    enum Variant {
        /// Тёплая акцентная подложка (`palette.soft` + значение в `palette.ink`)
        case warmTint
        /// Нейтральная подложка (`DSColors.bgGrouped` + значение в `DSColors.textPrimary`)
        case neutral
    }

    @Environment(\.dsPalette) private var palette

    let label: String
    let value: String
    let variant: Variant

    init(
        label: String,
        value: String,
        variant: Variant = .warmTint
    ) {
        self.label = label
        self.value = value
        self.variant = variant
    }

    private var backgroundColor: Color {
        switch variant {
        case .warmTint: palette.soft
        case .neutral: DSColors.bgGrouped
        }
    }

    private var valueColor: Color {
        switch variant {
        case .warmTint: palette.ink
        case .neutral: DSColors.textPrimary
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            Text(label)
                .dsTextStyle(.caption1, color: DSColors.textSecondary)
                .lineLimit(1)

            Text(value)
                .dsTextStyle(.statValue, color: valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, DSSpacing.sm)
        .padding(.horizontal, DSSpacing.sm)
        .background(
            RoundedRectangle.ds(DSRadius.sm)
                .fill(backgroundColor)
        )
    }
}

#Preview {
    HStack(spacing: DSSpacing.xs) {
        DSStatTile(label: "Вес", value: "28 кг")
        DSStatTile(label: "Пол", value: "Мальчик")
        DSStatTile(label: "Возраст", value: "3 года", variant: .neutral)
    }
    .padding()
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
