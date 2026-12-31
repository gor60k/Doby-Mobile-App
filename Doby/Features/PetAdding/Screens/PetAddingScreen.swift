import SwiftUI

struct PetAddingScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dsPalette) private var palette

    @State private var viewModel: PetAddingViewModel

    init(viewModel: PetAddingViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private func addPet() {
        Task {
            let isCreated = await viewModel.addPet()

            if isCreated {
                dismiss()
            }
        }
    }

    var body: some View {
        PetAddingContentView(
            form: $viewModel.form,
            photoItems: viewModel.photoItems,
            isProcessingPhotos: viewModel.isProcessingPhotos,
            warningTagsViewModel: $viewModel.warningTagsViewModel,
            featureTagsViewModel: $viewModel.featureTagsViewModel,
            onAddPhotos: { items in
                await viewModel.addPhotos(from: items)
            },
            onDeletePhoto: { id in
                viewModel.removePhoto(id: id)
            },
            addPet: addPet,
            isLoading: viewModel.isLoading || viewModel.isProcessingPhotos
        )
        .scrollContentBackground(.hidden)
        .dsCanvasBackground()
        .tint(palette.ink)
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Новый питомец")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .errorAlert(for: viewModel)
    }
}

#Preview("Пустая форма") {
    NavigationStack {
        PetAddingScreen(viewModel: .mock)
    }
    .PreviewAppEnvironment()
}

#Preview("Заполненная") {
    NavigationStack {
        PetAddingScreen(viewModel: .previewFilled)
    }
    .PreviewAppEnvironment()
}
