import SwiftUI

struct PrimaryCollapsibleSection<Content: View>: View {
    let title: String
    let icon: String?
    @ViewBuilder let content: () -> Content

    @State private var isExpanded = true

    init(
        title: String,
        icon: String? = nil,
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
    var chevronIcon: String = "chevron.up"

    func makeBody(configuration: Configuration) -> some View {
        Button {
            withAnimation(DSMotion.standard) {
                configuration.isExpanded.toggle()
            }
        } label: {
            HStack(spacing: DSSpacing.xs) {
                configuration.label
                Spacer(minLength: DSSpacing.xs)
                Image(systemName: chevronIcon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(DSColors.textMuted)
                    .rotationEffect(.degrees(configuration.isExpanded ? 180 : 90))
            }
            .frame(minHeight: DSSpacing.minTouchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)

        if configuration.isExpanded {
            configuration.content
        }
    }
}
