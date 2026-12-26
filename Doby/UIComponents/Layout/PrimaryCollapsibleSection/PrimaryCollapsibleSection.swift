import SwiftUI

struct PrimaryCollapsibleSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    @State private var isExpanded = true

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            DisclosureGroup(isExpanded: $isExpanded) {
                content()
            } label: {
                DividerWithTitle(title: title)
                    .contentShape(Rectangle())
            }
            .disclosureGroupStyle(PlainDisclosureGroupStyle())
        }
    }
}

struct PlainDisclosureGroupStyle: DisclosureGroupStyle {
    @Environment(PrimaryColorService.self) var primaryColorService
    
    var chevronIcon: String = "chevron.up"
    func makeBody(configuration: Configuration) -> some View {
        Button {
            withAnimation {
                configuration.isExpanded.toggle()
            }
        } label: {
            HStack {
                configuration.label
                Spacer()
                Image(systemName: chevronIcon)
                    .foregroundStyle(primaryColorService.primaryColor.color)
                    .rotationEffect(.degrees(configuration.isExpanded ? 180 : 90))
                    .animation(.easeInOut(duration: 0.2), value: configuration.isExpanded)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)

        if configuration.isExpanded {
            configuration.content
        }
    }
}
