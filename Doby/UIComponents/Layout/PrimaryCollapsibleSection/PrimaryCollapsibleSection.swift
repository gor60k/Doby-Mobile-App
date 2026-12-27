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
    var chevronIcon: String = "chevron.down"

    func makeBody(configuration: Configuration) -> some View {
        Button {
            withAnimation(DSMotion.standard) {
                configuration.isExpanded.toggle()
            }
        } label: {
            HStack(spacing: DSSpacing.xs) {
                configuration.label

                Image(systemName: chevronIcon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(DSColors.textMuted)
                    .rotationEffect(.degrees(configuration.isExpanded ? 0 : -90))
                    .frame(width: 24, height: 24)
            }
            .frame(minHeight: DSSpacing.controlHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)

        if configuration.isExpanded {
            configuration.content
                .transition(.opacity)
        }
    }
}
