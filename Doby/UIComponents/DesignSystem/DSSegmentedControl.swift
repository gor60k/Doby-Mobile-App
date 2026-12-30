import SwiftUI

/// Сегментированный переключатель (40 pt визуальный трек, 44 pt зона касания, нейтральный трек `bgGrouped`, активный `bgSurface`).
struct DSSegmentedControl<Option: Hashable>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Binding var selection: Option
    let options: [Option]
    let title: (Option) -> String

    @Namespace private var selectionNamespace

    var body: some View {
        HStack(spacing: DSSpacing.xxs) {
            ForEach(options, id: \.self) { option in
                let isSelected = selection == option
                Button {
                    guard selection != option else { return }
                    DSMotion.withMotion(DSMotion.fast, reduceMotion: reduceMotion) {
                        selection = option
                    }
                } label: {
                    Text(title(option))
                        .dsTextStyle(
                            .subheadline,
                            color: isSelected ? DSColors.textPrimary : DSColors.textSecondary,
                            weight: isSelected ? .semibold : .medium
                        )
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .frame(maxWidth: .infinity, minHeight: DSSpacing.controlHeight - DSSpacing.xs)
                        .padding(.horizontal, DSSpacing.xs)
                        .background {
                            if isSelected {
                                segmentIndicator
                            }
                        }
                        .frame(minHeight: DSSpacing.minTouchTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, DSSpacing.xxs)
        .frame(minHeight: DSSpacing.minTouchTarget)
        .background(
            RoundedRectangle.ds(DSRadius.sm)
                .fill(DSColors.bgGrouped)
                .frame(height: DSSpacing.controlHeight)
        )
        .sensoryFeedback(.selection, trigger: selection)
    }

    @ViewBuilder
    private var segmentIndicator: some View {
        let shape = RoundedRectangle.ds(
            DSRadius.nested(outer: DSRadius.sm, padding: DSSpacing.xxs)
        )
        .fill(DSColors.bgSurface)
        .dsShadow(.subtle)

        if reduceMotion {
            shape
        } else {
            shape.matchedGeometryEffect(id: "segmentIndicator", in: selectionNamespace)
        }
    }
}

#Preview {
    struct Demo: View {
        @State private var selected = "Прогулка"
        var body: some View {
            DSSegmentedControl(
                selection: $selected,
                options: ["Прогулка", "Передержка", "Няня"],
                title: { $0 }
            )
            .padding()
            .dsCanvasBackground()
        }
    }
    return Demo()
}
