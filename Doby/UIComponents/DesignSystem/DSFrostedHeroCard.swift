import SwiftUI

/// Полупрозрачная hero-карточка (`Frosted Hero Card` из Figma).
/// Используется как оверлей-элемент на стыке фото и контента, поддерживает компактное закреплённое состояние.
struct DSFrostedHeroCard<Content: View, Trailing: View>: View {
    private let isCompact: Bool
    private let content: Content
    private let trailing: Trailing

    init(
        isCompact: Bool = false,
        @ViewBuilder content: () -> Content,
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self.isCompact = isCompact
        self.content = content()
        self.trailing = trailing()
    }

    var body: some View {
        HStack(alignment: .center, spacing: DSSpacing.sm) {
            content
                .frame(maxWidth: .infinity, alignment: .leading)

            trailing
        }
        .padding(.vertical, isCompact ? DSSpacing.xs : DSSpacing.md)
        .padding(.horizontal, isCompact ? DSSpacing.sm : DSSpacing.md)
        .dsFrostedSurface(radius: isCompact ? DSRadius.lg : DSRadius.xl)
        .animation(DSMotion.standard, value: isCompact)
    }
}

#Preview {
    ZStack {
        DSAccentPalette.honeyAmber.studio.ignoresSafeArea()

        VStack(spacing: DSSpacing.md) {
            DSFrostedHeroCard {
                VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                    Text("Арчи")
                        .dsTextStyle(.title2, color: DSColors.textPrimary)
                    Text("Золотистый ретривер · 3 года")
                        .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                }
            } trailing: {
                Text("♂")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(DSAccentPalette.honeyAmber.onPrimary)
                    .frame(width: 40, height: 40)
                    .background(
                        RoundedRectangle.ds(DSRadius.sm)
                            .fill(DSAccentPalette.honeyAmber.primary)
                    )
            }

            DSFrostedHeroCard(isCompact: true) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Арчи")
                        .dsTextStyle(.headline, color: DSColors.textPrimary)
                    Text("Золотистый ретривер · 3 года")
                        .dsTextStyle(.caption1, color: DSColors.textSecondary)
                }
            } trailing: {
                Text("♂")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(DSAccentPalette.honeyAmber.onPrimary)
                    .frame(width: 36, height: 36)
                    .background(
                        RoundedRectangle.ds(DSRadius.sm)
                            .fill(DSAccentPalette.honeyAmber.primary)
                    )
            }
        }
        .padding(.horizontal, DSSpacing.md)
    }
}
