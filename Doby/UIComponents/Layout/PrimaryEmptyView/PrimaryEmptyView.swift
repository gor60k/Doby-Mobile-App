import SwiftUI

struct PrimaryEmptyView: View {
    @Environment(\.dsPalette) private var palette
    @Environment(\.userTarget) private var target

    let icon: DSIcon?
    let title: String
    let description: String
    let buttonTitle: String
    let buttonIcon: DSIcon?
    let showsAction: Bool?
    let action: () -> Void

    init(
        icon: DSIcon? = nil,
        title: String,
        description: String,
        buttonTitle: String = "",
        buttonIcon: DSIcon? = nil,
        showsAction: Bool? = nil,
        action: @escaping () -> Void = {}
    ) {
        self.icon = icon
        self.title = title
        self.description = description
        self.buttonTitle = buttonTitle
        self.buttonIcon = buttonIcon
        self.showsAction = showsAction
        self.action = action
    }

    private var shouldShowDetails: Bool {
        showsAction ?? target.isCurrentUser
    }
    var body: some View {
        VStack(alignment: .center, spacing: DSSpacing.md) {
            if let icon {
                ZStack {
                    RoundedRectangle.ds(DSRadius.sm)
                        .fill(DSColors.bgGrouped)
                        .frame(width: 48, height: 48)

                    DSIconView(icon, size: 22)
                        .foregroundStyle(DSColors.textSecondary)
                }
                .accessibilityHidden(true)
            }

            VStack(spacing: DSSpacing.xxs) {
                Text(title)
                    .dsTextStyle(.headline, color: DSColors.textPrimary)
                    .multilineTextAlignment(.center)

                if shouldShowDetails, !description.isEmpty {
                    Text(description)
                        .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }

            if shouldShowDetails, !buttonTitle.isEmpty {
                Button(action: action) {
                    HStack(spacing: DSSpacing.xs) {
                        if let buttonIcon {
                            DSIconView(buttonIcon, size: 20)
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
                .buttonStyle(.dsPressScale)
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
        icon: .petAbout,
        title: "Питомцев пока нет",
        description: "Добавьте питомца, чтобы заполнить его карточку",
        buttonTitle: "Добавить питомца",
        action: {}
    )
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
