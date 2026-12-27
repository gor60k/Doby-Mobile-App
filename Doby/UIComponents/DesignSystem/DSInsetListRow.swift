import SwiftUI

/// Строка Inset Grouped списка (`iOS/Inset List Row` из Figma: 56 pt, иконка `30×30 r=8`).
struct DSInsetListRow: View {
    enum Accessory {
        case chevron
        case value(String)
        case check(Bool)
        case none
    }

    @Environment(\.dsPalette) private var palette

    let icon: String?
    let title: String
    let subtitle: String?
    let accessory: Accessory
    let isDestructive: Bool

    init(
        icon: String? = nil,
        title: String,
        subtitle: String? = nil,
        accessory: Accessory = .chevron,
        isDestructive: Bool = false
    ) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.accessory = accessory
        self.isDestructive = isDestructive
    }

    private var iconBackground: Color {
        isDestructive ? DSColors.dangerSoft : DSColors.bgGrouped
    }

    private var iconForeground: Color {
        isDestructive ? DSColors.danger : DSColors.textPrimary
    }

    var body: some View {
        HStack(spacing: DSSpacing.sm) {
            if let icon, !icon.isEmpty {
                ZStack {
                    RoundedRectangle.ds(DSRadius.xs)
                        .fill(iconBackground)
                        .frame(width: 32, height: 32)

                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(iconForeground)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .dsTextStyle(.body, color: isDestructive ? DSColors.danger : DSColors.textPrimary)

                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .dsTextStyle(.caption1, color: DSColors.textMuted)
                }
            }

            Spacer(minLength: DSSpacing.xs)

            switch accessory {
            case .chevron:
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(DSColors.textMuted)

            case .value(let text):
                Text(text)
                    .dsTextStyle(.subheadline, color: DSColors.textSecondary)

            case .check(let isSelected):
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(palette.ink)
                } else {
                    Circle()
                        .stroke(DSColors.borderHairline, lineWidth: 1.5)
                        .frame(width: 20, height: 20)
                }

            case .none:
                EmptyView()
            }
        }
        .padding(.horizontal, DSSpacing.md)
        .frame(minHeight: DSSpacing.insetRowHeight)
        .contentShape(Rectangle())
    }
}

/// Контейнер Inset Grouped карточки (`bgSurface`, `r=16`, `1pt borderHairline`, мягкая тень в Light).
struct DSInsetGroupedCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            content()
        }
        .dsCardSurface(radius: DSRadius.lg, hasShadow: true)
    }
}

/// Тонкий разделитель между строками `DSInsetGroupedCard`.
struct DSListDivider: View {
    let insetLeading: CGFloat

    init(insetLeading: CGFloat = 60) {
        self.insetLeading = insetLeading
    }

    var body: some View {
        Rectangle()
            .fill(DSColors.borderHairline)
            .frame(height: 1)
            .padding(.leading, insetLeading)
    }
}

#Preview {
    DSInsetGroupedCard {
        DSInsetListRow(icon: "paintbrush.fill", title: "Оформление", subtitle: "Янтарный · Светлая")
        DSListDivider()
        DSInsetListRow(icon: "bell.fill", title: "Уведомления", accessory: .value("Вкл"))
        DSListDivider()
        DSInsetListRow(icon: "checkmark.shield.fill", title: "Безопасность", accessory: .check(true))
    }
    .padding()
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
