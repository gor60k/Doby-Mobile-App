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
            Spacer()

            ZStack {
                Circle()
                    .fill(palette.soft)
                    .frame(width: 88, height: 88)

                Image(systemName: icon)
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundStyle(palette.ink)
            }

            VStack(spacing: DSSpacing.xs) {
                Text(title)
                    .dsTextStyle(.title3, color: DSColors.textPrimary)
                    .multilineTextAlignment(.center)

                if target.isCurrentUser {
                    Text(description)
                        .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }

            if target.isCurrentUser {
                PrimaryButton(
                    title: buttonTitle,
                    icon: buttonIcon,
                    action: action,
                    size: .medium
                )
                .padding(.top, DSSpacing.xs)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .padding(.horizontal, DSSpacing.screenHorizontal)
    }
}

#Preview {
    PrimaryEmptyView(
        icon: "pawprint.fill",
        title: "Питомцев пока нет",
        description: "Добавьте своего первого хвостика, чтобы заполнить его карточку",
        buttonTitle: "Добавить питомца",
        buttonIcon: "plus",
        action: {}
    )
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
