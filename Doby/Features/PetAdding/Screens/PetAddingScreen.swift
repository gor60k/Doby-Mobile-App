import SwiftUI
import PhotosUI

struct PetAddingScreen: View {
    @Environment(PetRouter.self) private var router
    
    @State private var viewModel: PetAddingViewModel
    
    init(viewModel: PetAddingViewModel) {
        _viewModel = State(initialValue: viewModel)
    }
    
    private func addPet() {
        Task {
            await viewModel.addPet()
            
            if viewModel.error == nil {
                router.pop()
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
        .alert("Не удалось добавить питомца",
               isPresented: $viewModel.isErrorPresented,
               presenting: viewModel.error) { _ in
            Button("OK", role: .cancel) {}
        } message: { error in
            Text(error)
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Добавьте питомца!")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }
}
