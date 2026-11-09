import SwiftUI

struct PetProfileScreen: View {
    @State private var viewModel: PetProfileViewModel

    // MARK: - Навигация
    let openSettings: (Int) -> Void

    init(
        viewModel: PetProfileViewModel,
        openSettings: @escaping (Int) -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        self.openSettings = openSettings
    }

    var body: some View {
        content
            .background(.primaryBackground)
            .ignoresSafeArea(edges: .top)
            .task { await viewModel.loadIfNeeded() }
            .petProfileToolbar(onEdit: { openSettings(viewModel.petId) })
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded(let pet):
            ScrollView {
                PetProfileContentView(pet: pet, infoItems: viewModel.infoItems)
            }
            .scrollIndicators(.hidden)
            .refreshable { await viewModel.refresh() }
        case .error(let error):
            Text(error.localizedDescription)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
