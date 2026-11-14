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
        Group {
            switch viewModel.state {
            case .idle:
                Text("Экран не начал загружаться")
                    .frame(maxWidth: .infinity)
                    .padding()
            case .loading:
                ProgressView()
            case .loaded:
                PetAddingContentView(
                    form: $viewModel.form,
                    selectedPhotoItems: $viewModel.selectedPhotoItems,
                    warningTagsViewModel: $viewModel.warningTagsViewModel,
                    featureTagsViewModel: $viewModel.featureTagsViewModel,
                    addPet: addPet,
                    isLoading: viewModel.isLoading
                )
            case .error(let error):
                Text(error.localizedDescription)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Добавьте питомца!")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .task {
            await viewModel.loadIfNeeded()
        }
    }
}
