import SwiftUI
import Observation

struct PrimaryTagsView: View {
    @Environment(\.dsPalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Bindable var viewModel: PrimaryTagsViewModel

    @FocusState private var isInputFocused: Bool
    @State private var tagMutationCount = 0

    private var chipStyle: DSBehaviorChip.Style {
        viewModel.type == .warning ? .danger : .standard(isSelected: false)
    }

    var body: some View {
        let motion = DSMotion.resolved(DSMotion.fast, reduceMotion: reduceMotion)

        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            HStack(spacing: DSSpacing.xs) {
                TextField(viewModel.placeholder, text: $viewModel.input)
                    .dsTextStyle(.body, color: DSColors.textPrimary)
                    .textInputAutocapitalization(.sentences)
                    .focused($isInputFocused)
                    .submitLabel(.done)
                    .onSubmit {
                        if !viewModel.isAddButtonDisabled {
                            handleAddTag()
                        }
                    }
                    .padding(.horizontal, DSSpacing.sm)
                    .frame(minHeight: DSSpacing.minTouchTarget)
                    .background(
                        RoundedRectangle.ds(DSRadius.xs)
                            .fill(DSColors.bgGrouped)
                    )
                    .overlay(
                        RoundedRectangle.ds(DSRadius.xs)
                            .stroke(
                                viewModel.showDuplicateHint
                                    ? DSColors.danger
                                    : (isInputFocused ? palette.border : Color.clear),
                                lineWidth: 1.5
                            )
                    )
                    .animation(motion, value: isInputFocused)
                    .animation(motion, value: viewModel.showDuplicateHint)

                Button(action: handleAddTag) {
                    Text("Добавить")
                        .dsTextStyle(
                            .footnote,
                            color: viewModel.isAddButtonDisabled ? DSColors.textMuted : palette.onPrimary,
                            weight: .semibold
                        )
                        .padding(.horizontal, DSSpacing.sm)
                        .frame(minHeight: DSSpacing.minTouchTarget)
                        .background(
                            RoundedRectangle.ds(DSRadius.xs)
                                .fill(viewModel.isAddButtonDisabled ? DSColors.bgGrouped : palette.primary)
                        )
                        .contentShape(RoundedRectangle.ds(DSRadius.xs))
                }
                .buttonStyle(.dsPressScale)
                .disabled(viewModel.isAddButtonDisabled)
                .animation(motion, value: viewModel.isAddButtonDisabled)
            }

            if viewModel.showDuplicateHint {
                Text("Такой тег уже добавлен")
                    .dsTextStyle(.caption1, color: DSColors.danger)
                    .transition(reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .top)))
            }

            if !viewModel.tags.isEmpty {
                TagFlow(
                    tags: viewModel.tags,
                    style: chipStyle,
                    onDelete: handleRemoveTag
                )
                .transition(.opacity)
            }
        }
        .padding(.vertical, DSSpacing.xxs)
        .animation(motion, value: viewModel.showDuplicateHint)
        .animation(DSMotion.resolved(DSMotion.standard, reduceMotion: reduceMotion), value: viewModel.tags.isEmpty)
        .sensoryFeedback(.impact(weight: .light), trigger: tagMutationCount)
        .sensoryFeedback(.warning, trigger: viewModel.duplicateAttemptCount)
    }

    // MARK: - Actions

    private func handleAddTag() {
        var didAdd = false
        DSMotion.withMotion(DSMotion.fast, reduceMotion: reduceMotion) {
            didAdd = viewModel.addTag()
        }
        if didAdd {
            tagMutationCount += 1
        }
    }

    private func handleRemoveTag(_ tag: String) {
        DSMotion.withMotion(DSMotion.fast, reduceMotion: reduceMotion) {
            viewModel.removeTag(tag)
        }
        tagMutationCount += 1
    }
}
