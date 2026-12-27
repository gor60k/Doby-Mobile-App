import SwiftUI

/// Полупрозрачная hero-карточка (`Frosted Hero Card` из Figma, `r=24`).
/// Используется строго как оверлей-элемент на стыке фото и нижнего листа.
struct DSFrostedHeroCard<Content: View, Trailing: View>: View {
    private let content: Content
    private let trailing: Trailing

    init(
        @ViewBuilder content: () -> Content,
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self.content = content()
        self.trailing = trailing()
    }

    var body: some View {
        HStack(alignment: .center, spacing: DSSpacing.sm) {
            content
                .frame(maxWidth: .infinity, alignment: .leading)

            trailing
        }
        .padding(.vertical, DSSpacing.md)
        .padding(.horizontal, DSSpacing.md)
        .dsFrostedSurface(radius: DSRadius.xl)
    }
}

#Preview {
    ZStack {
        DSAccentPalette.honeyAmber.studio.ignoresSafeArea()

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
        .padding(.horizontal, DSSpacing.md)
    }
}
