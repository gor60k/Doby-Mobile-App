import SwiftUI

struct TagFlow: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let tags: [String]
    let style: DSBehaviorChip.Style
    let onDelete: (String) -> Void

    init(
        tags: [String],
        style: DSBehaviorChip.Style = .standard(isSelected: false),
        onDelete: @escaping (String) -> Void
    ) {
        self.tags = tags
        self.style = style
        self.onDelete = onDelete
    }

    var body: some View {
        FlowLayout(spacing: DSSpacing.xs) {
            ForEach(tags, id: \.self) { tag in
                DSBehaviorChip(
                    title: tag,
                    style: style,
                    onRemove: {
                        onDelete(tag)
                    }
                )
                .transition(
                    reduceMotion
                        ? .opacity
                        : .scale(scale: 0.85).combined(with: .opacity)
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(
            DSMotion.resolved(DSMotion.standard, reduceMotion: reduceMotion),
            value: tags
        )
    }
}
