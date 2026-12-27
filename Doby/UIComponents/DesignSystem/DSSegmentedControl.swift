import SwiftUI

/// Сегментированный переключатель (40 pt, нейтральный трек `bgGrouped`, активный `bgSurface`).
struct DSSegmentedControl<Option: Hashable>: View {
    @Binding var selection: Option
    let options: [Option]
    let title: (Option) -> String

    @Namespace private var selectionNamespace

    var body: some View {
        HStack(spacing: DSSpacing.xxs) {
            ForEach(options, id: \.self) { option in
                let isSelected = selection == option
                Button {
                    withAnimation(DSMotion.fast) {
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
                                RoundedRectangle.ds(DSRadius.nested(outer: DSRadius.sm, padding: DSSpacing.xxs))
                                    .fill(DSColors.bgSurface)
                                    .dsShadow(.subtle)
                                    .matchedGeometryEffect(id: "segmentIndicator", in: selectionNamespace)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(DSSpacing.xxs)
        .frame(height: DSSpacing.controlHeight)
        .background(
            RoundedRectangle.ds(DSRadius.sm)
                .fill(DSColors.bgGrouped)
        )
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
