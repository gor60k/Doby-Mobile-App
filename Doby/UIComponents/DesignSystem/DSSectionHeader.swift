import SwiftUI

/// Заголовок секции (`Section Header`: нейтральная иконка + `title3` + опциональный экшн).
struct DSSectionHeader: View {
    @Environment(\.dsPalette) private var palette

    let title: String
    let icon: String?
    let actionTitle: String?
    let action: (() -> Void)?

    init(
        title: String,
        icon: String? = nil,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.icon = icon
        self.actionTitle = actionTitle
        self.action = action
    }

    var body: some View {
        HStack(spacing: DSSpacing.xs) {
            if let icon, !icon.isEmpty {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(DSColors.textPrimary)
                    .frame(width: 20, height: 20)
            }

            Text(title)
                .dsTextStyle(.title3, color: DSColors.textPrimary)

            Spacer(minLength: DSSpacing.xs)

            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .dsTextStyle(.callout, color: palette.ink)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    VStack(spacing: DSSpacing.md) {
        DSSectionHeader(title: "О питомце", icon: "pawprint")
        DSSectionHeader(title: "Особенности", icon: "tag", actionTitle: "Изменить") {}
    }
    .padding()
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
