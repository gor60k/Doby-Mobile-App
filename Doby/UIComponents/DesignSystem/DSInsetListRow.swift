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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let icon: DSIcon?
    let title: String
    let subtitle: String?
    let accessory: Accessory
    let isDestructive: Bool

    init(
        icon: DSIcon? = nil,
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

    private var isSelectedCheck: Bool {
        if case .check(true) = accessory {
            return true
        }
        return false
    }

    var body: some View {
        HStack(spacing: DSSpacing.sm) {
            if let icon {
                ZStack {
                    RoundedRectangle.ds(DSRadius.xs)
                        .fill(iconBackground)
                        .frame(width: 32, height: 32)

                    DSIconView(icon, size: 18)
                        .foregroundStyle(iconForeground)
                }
                .accessibilityHidden(true)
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
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(DSColors.textMuted)
                    .accessibilityHidden(true)

            case .value(let text):
                Text(text)
                    .dsTextStyle(.subheadline, color: DSColors.textSecondary)

            case .check(let isSelected):
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(isSelected ? palette.ink : DSColors.borderHairline)
                    .contentTransition(.symbolEffect(.replace))
                    .animation(
                        DSMotion.resolved(DSMotion.fast, reduceMotion: reduceMotion),
                        value: isSelected
                    )
                    .accessibilityHidden(true)

            case .none:
                EmptyView()
            }
        }
        .padding(.horizontal, DSSpacing.md)
        .frame(minHeight: DSSpacing.insetRowHeight)
        .contentShape(Rectangle())
        .accessibilityAddTraits(isSelectedCheck ? .isSelected : [])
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
        DSInsetListRow(icon: .settingsAppearance, title: "Оформление", subtitle: "Янтарный · Светлая")
        DSListDivider()
        DSInsetListRow(icon: .settingsNotifications, title: "Уведомления", accessory: .value("Вкл"))
        DSListDivider()
        DSInsetListRow(icon: .settingsSecurity, title: "Безопасность", accessory: .check(true))
    }
    .padding()
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
