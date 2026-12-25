import SwiftUI

struct PetScreen: View {

    @State private var viewModel: PetViewModel
    @State private var isEditing = false

    // MARK: - Navigation

    let openPetAdding: () -> Void
    let openPetProfile: (Int) -> Void

    // MARK: - Init

    init(
        viewModel: PetViewModel,
        openPetAdding: @escaping () -> Void,
        openPetProfile: @escaping (Int) -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        self.openPetAdding = openPetAdding
        self.openPetProfile = openPetProfile
    }

    // MARK: - Actions

    private func deletePet(id: Int) {
        Task {
            await viewModel.deletePet(id: id)
        }
    }

    private var actions: PetContentActions {
        .init(
            openPetAdding: openPetAdding,
            deletePet: deletePet(id:),
            openPetProfile: openPetProfile
        )
    }

    // MARK: - Content

    var body: some View {
        ScrollView {
            content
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
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.loadable.state {

        case .idle:
            EmptyView()

        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity)

        case .loaded:
            PetContentView(
                pets: viewModel.pets,
                actions: actions,
                isEditing: isEditing
            )

        case .error(let error):
            ContentUnavailableView {
                Label("Не удалось загрузить питомцев", systemImage: "exclamationmark.triangle")
            } description: {
                Text(error.localizedDescription)
            } actions: {
                Button("Повторить") {
                    Task {
                        await viewModel.refresh()
                    }
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.top, 40)
        }
    }
}
