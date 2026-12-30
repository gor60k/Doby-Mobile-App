import SwiftUI

/// Капсульный чипс поведения / тегов (`Behavior Chip` из Figma).
struct DSBehaviorChip: View {
    enum Style: Equatable {
        /// Обычный или выбранный чипс с акцентной обводкой
        case standard(isSelected: Bool = false)
        /// Предупреждающий чипс (аллергии, важные заметки)
        case danger
        /// Подтверждённый / позитивный чипс
        case verified
    }

    @Environment(\.dsPalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let title: String
    let icon: DSIcon?
    let style: Style
    let onTap: (() -> Void)?
    let onRemove: (() -> Void)?

    @State private var tapCount = 0

    init(
        title: String,
        icon: DSIcon? = nil,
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

    private var labelContent: some View {
        HStack(spacing: DSSpacing.xs) {
            if let icon {
                DSIconView(icon, size: 15)
            }

            Text(title)
                .dsTextStyle(.footnote)
                .lineLimit(1)
        }
    }

    private func styledCapsule<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .foregroundStyle(foregroundColor)
            .padding(.leading, DSSpacing.md)
            .padding(.trailing, onRemove == nil ? DSSpacing.md : DSSpacing.xs)
            .frame(minHeight: DSSpacing.chipHeight)
            .background(Capsule().fill(backgroundColor))
            .overlay(Capsule().stroke(borderColor, lineWidth: 1))
            .animation(
                DSMotion.resolved(DSMotion.fast, reduceMotion: reduceMotion),
                value: style
            )
    }

    var body: some View {
        Group {
            if let onTap, onRemove == nil {
                Button {
                    tapCount += 1
                    onTap()
                } label: {
                    styledCapsule {
                        labelContent
                            .padding(.vertical, DSSpacing.xs)
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(.dsPressScale)
            } else {
                styledCapsule {
                    HStack(spacing: DSSpacing.xxs) {
                        if let onTap {
                            Button {
                                tapCount += 1
                                onTap()
                            } label: {
                                labelContent
                                    .padding(.vertical, DSSpacing.xs)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.dsPressScale)
                        } else {
                            labelContent
                                .padding(.vertical, DSSpacing.xs)
                        }

                        if let onRemove {
                            Button(action: onRemove) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 14))
                                    .foregroundStyle(style == .danger ? DSColors.danger.opacity(0.75) : DSColors.textMuted)
                                    .frame(minWidth: 32, minHeight: DSSpacing.chipHeight)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.dsPressScale)
                            .accessibilityLabel("Удалить \(title)")
                        }
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: tapCount)
    }
}

#Preview {
    FlowLayout(spacing: DSSpacing.xs) {
        DSBehaviorChip(title: "Дружелюбный")
        DSBehaviorChip(title: "Любит детей", style: .standard(isSelected: true))
        DSBehaviorChip(title: "Аллергия на курицу", icon: .petCareNote, style: .danger)
        DSBehaviorChip(title: "Привит", icon: .sitterVerified, style: .verified)
        DSBehaviorChip(title: "Тянет поводок", onRemove: {})
    }
    .padding()
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
