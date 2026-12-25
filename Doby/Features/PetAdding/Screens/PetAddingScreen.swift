import SwiftUI

struct PetAddingScreen: View {

    @Environment(\.dismiss) private var dismiss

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
            selectedPhotoItems: $viewModel.selectedPhotoItems,
            warningTagsViewModel: $viewModel.warningTagsViewModel,
            featureTagsViewModel: $viewModel.featureTagsViewModel,
            addPet: addPet,
            isLoading: viewModel.isLoading
        )
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Добавьте питомца!")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Готово") {
                    UIApplication.shared.sendAction(
                        #selector(UIResponder.resignFirstResponder),
                        to: nil,
                        from: nil,
                        for: nil
                    )
                }
            }
        }
        .errorAlert(for: viewModel)
    }
}
