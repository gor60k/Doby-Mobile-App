import SwiftUI

struct PetProfileTagsView: View {
    let tags: [String]
    let style: DSBehaviorChip.Style

    init(
        tags: [String],
        style: DSBehaviorChip.Style = .standard(isSelected: false)
    ) {
        self.tags = tags
        self.style = style
    }

    var body: some View {
        if tags.isEmpty {
            Text("Не указано")
                .dsTextStyle(.subheadline, color: DSColors.textMuted)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, DSSpacing.xxs)
        } else {
            FlowLayout(spacing: DSSpacing.xs) {
                ForEach(tags, id: \.self) { tag in
                    DSBehaviorChip(
                        title: tag,
                        style: style
                    )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
