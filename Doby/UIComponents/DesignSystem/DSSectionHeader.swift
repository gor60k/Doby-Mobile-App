import SwiftUI

/// Заголовок секции (`Section Header`: нейтральная иконка + `title3` + опциональный экшн).
struct DSSectionHeader: View {
    @Environment(\.dsPalette) private var palette

    let title: String
    let icon: DSIcon?
    let actionTitle: String?
    let action: (() -> Void)?

    init(
        title: String,
        icon: DSIcon? = nil,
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
            if let icon {
                DSIconView(icon, size: 20)
                    .foregroundStyle(DSColors.textPrimary)
            }

            Text(title)
                .dsTextStyle(.title3, color: DSColors.textPrimary)

            Spacer(minLength: DSSpacing.xs)

            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .dsTextStyle(.callout, color: palette.ink)
                        .frame(minHeight: DSSpacing.minTouchTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.dsPressScale)
            }
        }
    }
}

#Preview {
    VStack(spacing: DSSpacing.md) {
        DSSectionHeader(title: "О питомце", icon: .petAbout)
        DSSectionHeader(title: "Особенности", icon: .petTraits, actionTitle: "Изменить") {}
    }
    .padding()
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
