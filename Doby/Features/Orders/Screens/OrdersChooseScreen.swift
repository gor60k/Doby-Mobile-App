import SwiftUI

struct OrdersChooseScreen: View {
    @Environment(\.dsPalette) private var palette

    let openSitters: (OrderType) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.xl) {
                VStack(alignment: .leading, spacing: DSSpacing.xs) {
                    Text("Выберите услугу")
                        .dsTextStyle(.display, color: DSColors.textPrimary)

                    Text("Выберите формат помощи для питомца")
                        .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                }
                .padding(.top, DSSpacing.sm)

                VStack(spacing: DSSpacing.sm) {
                    ServiceCard(
                        title: "Передержка",
                        subtitle: "Питомец живёт у ситтера дома",
                        icon: "house",
                        iconBackground: palette.soft,
                        iconForeground: palette.ink,
                        action: { openSitters(.boarding) }
                    )

                    ServiceCard(
                        title: "Выгул",
                        subtitle: "Прогулки в удобное время",
                        icon: "figure.walk",
                        iconBackground: palette.soft,
                        iconForeground: palette.ink,
                        action: { openSitters(.walking) }
                    )

                    ServiceCard(
                        title: "Няня",
                        subtitle: "Кормление и уход у вас дома",
                        icon: "heart.text.square",
                        iconBackground: palette.soft,
                        iconForeground: palette.ink,
                        action: { openSitters(.daycare) }
                    )
                }
            }
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .padding(.bottom, DSSpacing.xl)
        }
        .dsCanvasBackground()
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ServiceCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let iconBackground: Color
    let iconForeground: Color

    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: DSSpacing.md) {
                ZStack {
                    RoundedRectangle.ds(DSRadius.sm)
                        .fill(iconBackground)

                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(iconForeground)
                }
                .frame(width: 52, height: 52)

                VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                    Text(title)
                        .dsTextStyle(.title3, color: DSColors.textPrimary)

                    Text(subtitle)
                        .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: DSSpacing.xs)

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(DSColors.textMuted)
            }
            .padding(DSSpacing.md)
            .dsCardSurface(radius: DSRadius.lg, hasShadow: true)
        }
        .buttonStyle(.plain)
    }
}

#Preview("Выбор услуги") {
    NavigationStack {
        OrdersChooseScreen(
            openSitters: { _ in }
        )
    }
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    NavigationStack {
        OrdersChooseScreen(
            openSitters: { _ in }
        )
    }
    .PreviewAppEnvironment(theme: .dark)
}
