import SwiftUI

/// Капсульный чипс поведения / тегов (`Behavior Chip` из Figma).
struct DSBehaviorChip: View {
    enum Style {
        /// Обычный или выбранный чипс с акцентной обводкой
        case standard(isSelected: Bool = false)
        /// Предупреждающий чипс (аллергии, важные заметки)
        case danger
        /// Подтверждённый / позитивный чипс
        case verified
    }

    @Environment(\.dsPalette) private var palette

    let title: String
    let icon: String?
    let style: Style
    let onTap: (() -> Void)?
    let onRemove: (() -> Void)?

    init(
        title: String,
        icon: String? = nil,
        style: Style = .standard(isSelected: false),
        onTap: (() -> Void)? = nil,
        onRemove: (() -> Void)? = nil
    ) {
        self.title = title
        self.icon = icon
        self.style = style
        self.onTap = onTap
        self.onRemove = onRemove
    }

    private var backgroundColor: Color {
        switch style {
        case .standard(let isSelected):
            isSelected ? palette.subtle : DSColors.bgSurface
        case .danger:
            DSColors.dangerSoft
        case .verified:
            DSColors.verifiedSoft
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .standard(let isSelected):
            isSelected ? palette.ink : DSColors.textPrimary
        case .danger:
            DSColors.danger
        case .verified:
            DSColors.verified
        }
    }

    private var borderColor: Color {
        switch style {
        case .standard:
            palette.border
        case .danger:
            DSColors.danger.opacity(0.24)
        case .verified:
            DSColors.verified.opacity(0.24)
        }
    }

    private var chipBody: some View {
        HStack(spacing: DSSpacing.xs) {
            if let icon, !icon.isEmpty {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
            }

            Text(title)
                .dsTextStyle(.footnote)
                .lineLimit(1)

            if let onRemove {
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(DSColors.textMuted)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Удалить \(title)")
            }
        }
        .foregroundStyle(foregroundColor)
        .padding(.vertical, DSSpacing.xs)
        .padding(.horizontal, DSSpacing.md)
        .frame(minHeight: DSSpacing.chipHeight)
        .background(Capsule().fill(backgroundColor))
        .overlay(Capsule().stroke(borderColor, lineWidth: 1))
    }

    var body: some View {
        if let onTap {
            Button(action: onTap) {
                chipBody
            }
            .buttonStyle(.plain)
        } else {
            chipBody
        }
    }
}

#Preview {
    FlowLayout(spacing: DSSpacing.xs) {
        DSBehaviorChip(title: "Дружелюбный")
        DSBehaviorChip(title: "Любит детей", style: .standard(isSelected: true))
        DSBehaviorChip(title: "Аллергия на курицу", icon: "exclamationmark.triangle.fill", style: .danger)
        DSBehaviorChip(title: "Привит", icon: "checkmark.seal.fill", style: .verified)
        DSBehaviorChip(title: "Тянет поводок", onRemove: {})
    }
    .padding()
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
