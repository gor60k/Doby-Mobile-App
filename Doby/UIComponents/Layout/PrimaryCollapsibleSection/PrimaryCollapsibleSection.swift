import SwiftUI

struct PrimaryCollapsibleSection<Content: View>: View {
    let title: String
    let icon: DSIcon?
    @ViewBuilder let content: () -> Content

    @State private var isExpanded = true

    init(
        title: String,
        icon: DSIcon? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.icon = icon
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            DisclosureGroup(isExpanded: $isExpanded) {
                content()
            } label: {
                if let icon {
                    DSSectionHeader(title: title, icon: icon)
                        .contentShape(Rectangle())
                } else {
                    DividerWithTitle(title: title)
                        .contentShape(Rectangle())
                }
            }
            .disclosureGroupStyle(PlainDisclosureGroupStyle())
        }
    }
}

struct PlainDisclosureGroupStyle: DisclosureGroupStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var chevronIcon: String = "chevron.down"

    func makeBody(configuration: Configuration) -> some View {
        let motion = DSMotion.resolved(DSMotion.standard, reduceMotion: reduceMotion)

        Button {
            DSMotion.withMotion(DSMotion.standard, reduceMotion: reduceMotion) {
                configuration.isExpanded.toggle()
            }
        } label: {
            HStack(spacing: DSSpacing.xs) {
                configuration.label

                Image(systemName: chevronIcon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(DSColors.textMuted)
                    .rotationEffect(.degrees(configuration.isExpanded ? 0 : -90))
                    .animation(motion, value: configuration.isExpanded)
                    .frame(width: 24, height: 24)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: DSSpacing.minTouchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(DSPressScaleButtonStyle(scale: 0.99, pressedOpacity: 0.85))
        .accessibilityValue(configuration.isExpanded ? "Развёрнуто" : "Свёрнуто")
        .sensoryFeedback(.selection, trigger: configuration.isExpanded)

        if configuration.isExpanded {
            configuration.content
                .clipped()
                .transition(.opacity)
        }
    }
}
