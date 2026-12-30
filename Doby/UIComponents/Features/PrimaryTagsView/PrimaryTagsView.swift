import SwiftUI
import Observation

struct PrimaryTagsView: View {
    @Environment(\.dsPalette) private var palette
    @Bindable var viewModel: PrimaryTagsViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            HStack(spacing: DSSpacing.xs) {
                TextField(viewModel.placeholder, text: $viewModel.input)
                    .dsTextStyle(.body, color: DSColors.textPrimary)
                    .textInputAutocapitalization(.sentences)
                    .submitLabel(.done)
                    .onSubmit {
                        if !viewModel.isAddButtonDisabled {
                            viewModel.addTag()
                        }
                    }
                    .padding(.horizontal, DSSpacing.sm)
                    .frame(minHeight: DSSpacing.controlHeight)
                    .background(
                        RoundedRectangle.ds(DSRadius.xs)
                            .fill(DSColors.bgGrouped)
                    )

                Button {
                    viewModel.addTag()
                } label: {
                    Text("Добавить")
                        .dsTextStyle(
                            .footnote,
                            color: viewModel.isAddButtonDisabled ? DSColors.textMuted : palette.onPrimary,
                            weight: .semibold
                        )
                        .padding(.horizontal, DSSpacing.sm)
                        .frame(minHeight: DSSpacing.controlHeight)
                        .background(
                            RoundedRectangle.ds(DSRadius.xs)
                                .fill(viewModel.isAddButtonDisabled ? DSColors.bgGrouped : palette.primary)
                        )
                        .contentShape(RoundedRectangle.ds(DSRadius.xs))
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isAddButtonDisabled)
                .animation(DSMotion.fast, value: viewModel.isAddButtonDisabled)
            }

            if !viewModel.tags.isEmpty {
                TagFlow(
                    tags: viewModel.tags,
                    onDelete: viewModel.removeTag
                )
            }
        }
        .padding(.vertical, DSSpacing.xxs)
    }
}
