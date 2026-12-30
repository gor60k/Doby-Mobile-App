import SwiftUI

struct PrimaryEmptyView: View {
    @Environment(\.dsPalette) private var palette
    @Environment(\.userTarget) private var target

    let icon: String
    let title: String
    let description: String
    let buttonTitle: String
    let buttonIcon: String
    let action: () -> Void

    var body: some View {
        VStack(alignment: .center, spacing: DSSpacing.md) {
            ZStack {
                RoundedRectangle.ds(DSRadius.sm)
                    .fill(DSColors.bgGrouped)
                    .frame(width: 48, height: 48)

                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(DSColors.textSecondary)
            }

            VStack(spacing: DSSpacing.xxs) {
                Text(title)
                    .dsTextStyle(.headline, color: DSColors.textPrimary)
                    .multilineTextAlignment(.center)

                if target.isCurrentUser, !description.isEmpty {
                    Text(description)
                        .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }

            if target.isCurrentUser, !buttonTitle.isEmpty {
                Button(action: action) {
                    HStack(spacing: DSSpacing.xs) {
                        if !buttonIcon.isEmpty {
                            Image(systemName: buttonIcon)
                                .font(.system(size: 14, weight: .semibold))
                        }

                        Text(buttonTitle)
                            .dsTextStyle(.callout, color: palette.onPrimary)
                    }
                    .foregroundStyle(palette.onPrimary)
                    .padding(.horizontal, DSSpacing.lg)
                    .frame(minHeight: DSSpacing.mediumButtonHeight)
                    .background(
                        RoundedRectangle.ds(DSRadius.md)
                            .fill(palette.primary)
                    )
                    .contentShape(RoundedRectangle.ds(DSRadius.md))
                }
                .buttonStyle(.plain)
                .padding(.top, DSSpacing.xxs)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DSSpacing.xl)
        .padding(.horizontal, DSSpacing.md)
    }
}

#Preview {
    PrimaryEmptyView(
        icon: "pawprint",
        title: "Питомцев пока нет",
        description: "Добавьте питомца, чтобы заполнить его карточку",
        buttonTitle: "Добавить питомца",
        buttonIcon: "plus",
        action: {}
    )
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
