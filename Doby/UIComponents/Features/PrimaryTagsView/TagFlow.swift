import SwiftUI

struct TagFlow: View {
    let tags: [String]
    let onDelete: (String) -> Void

    var body: some View {
        FlowLayout(spacing: DSSpacing.xs) {
            ForEach(tags, id: \.self) { tag in
                DSBehaviorChip(
                    title: tag,
                    style: .standard(isSelected: false),
                    onRemove: {
                        onDelete(tag)
                    }
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
