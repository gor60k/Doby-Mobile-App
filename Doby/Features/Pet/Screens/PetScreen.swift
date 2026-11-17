import SwiftUI

struct PetScreen: View {
    @Environment(PrimaryColorService.self) private var primaryColorService
    
    @State var viewModel: PetViewModel
    @State private var isEditing = false
    
    // MARK: - Функции для переходов к дочерним экранам
    let openPetAdding: () -> Void
    let openPetProfile: (Int) -> Void
    private func deletePet(id: Int) {
        Task {
            await viewModel.deletePet(id: id)
        }
    }
    
    var actions: PetContentActions {
        .init(
            openPetAdding: openPetAdding,
            deletePet: deletePet(id:),
            openPetProfile: openPetProfile
        )
    }
    
    init(
        viewModel: PetViewModel,
        openPetAdding: @escaping () -> Void,
        openPetProfile: @escaping (Int) -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        
        self.openPetAdding = openPetAdding
        self.openPetProfile = openPetProfile
    }
    
    var body: some View {
        ScrollView {
            switch viewModel.state {
            case .idle:
                Text("Экран не начал загружаться")
            case .loading:
                ProgressView()
            case .loaded:
                PetContentView(
                    pets: viewModel.pets,
                    actions: actions,
                    isEditing: isEditing
                )
            case .error(let error):
                Text(error.localizedDescription)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
        .navigationTitle("Питомцы")
        .navigationBarTitleDisplayMode(.inline)
        .petToolbar(isEditing: $isEditing) {
            openPetAdding()
        }
        .task {
            await viewModel.loadIfNeeded()
        }
        .refreshable {
            await viewModel.refresh()
        }
        .errorAlert($viewModel.actionError)
    }
}
