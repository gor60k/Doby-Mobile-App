import SwiftUI

struct PetScreen: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var viewModel: PetViewModel
    @State private var isEditing = false
    @State private var petPendingDelete: Pet?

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

    private func requestDeletePet(id: Int) {
        petPendingDelete = viewModel.pets.first(where: { $0.id == id })
    }

    private func confirmDeletePet(_ pet: Pet) {
        petPendingDelete = nil
        Task {
            await viewModel.deletePet(id: pet.id)
        }
    }

    private var actions: PetContentActions {
        .init(
            openPetAdding: openPetAdding,
            deletePet: requestDeletePet(id:),
            openPetProfile: openPetProfile
        )
    }

    // MARK: - Content

    var body: some View {
        ScrollView {
            content
        }
        .dsCanvasBackground()
        .navigationTitle("Питомцы")
        .navigationBarTitleDisplayMode(.inline)
        .petToolbar(isEditing: $isEditing) {
            openPetAdding()
        }
        .task {
            if viewModel.loadable.isLoaded {
                await viewModel.refresh()
            } else {
                await viewModel.loadIfNeeded()
            }
        }
        .refreshable {
            await viewModel.refresh()
        }
        .confirmationDialog(
            "Удалить питомца?",
            isPresented: Binding(
                get: { petPendingDelete != nil },
                set: { if !$0 { petPendingDelete = nil } }
            ),
            titleVisibility: .visible,
            presenting: petPendingDelete
        ) { pet in
            Button("Удалить «\(pet.name)»", role: .destructive) {
                confirmDeletePet(pet)
            }
            Button("Отмена", role: .cancel) {
                petPendingDelete = nil
            }
        } message: { _ in
            Text("Это действие нельзя отменить")
        }
        .errorAlert(for: viewModel)
    }

    @ViewBuilder
    private var content: some View {
        Group {
            switch viewModel.loadable.state {

            case .idle, .loading:
                DSPetListSkeletonView()
                    .transition(.opacity)

            case .loaded:
                VStack(spacing: 0) {
                    if viewModel.loadable.isStale {
                        DSStaleBanner(
                            error: viewModel.loadable.staleError,
                            isRefreshing: viewModel.loadable.isRefreshing,
                            onRetry: {
                                Task {
                                    await viewModel.refresh()
                                }
                            }
                        )
                        .padding(.horizontal, DSSpacing.screenHorizontal)
                        .padding(.top, DSSpacing.sm)
                    }

                    PetContentView(
                        pets: viewModel.pets,
                        actions: actions,
                        isEditing: isEditing
                    )
                }
                .animation(
                    DSMotion.resolved(DSMotion.standard, reduceMotion: reduceMotion),
                    value: viewModel.loadable.isStale
                )
                .transition(.opacity)

            case .error(let error):
                ContentUnavailableView {
                    Label("Не удалось загрузить питомцев", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(error.localizedDescription)
                } actions: {
                    PrimaryButton(
                        title: "Повторить",
                        action: {
                            Task {
                                await viewModel.refresh()
                            }
                        },
                        size: .medium
                    )
                    .frame(maxWidth: 200)
                }
                .containerRelativeFrame(.vertical)
                .transition(.opacity)
            }
        }
        .animation(
            DSMotion.resolved(DSMotion.standard, reduceMotion: reduceMotion),
            value: viewModel.loadable.phase
        )
    }
}

#Preview("Питомцы") {
    NavigationStack {
        PetScreen(
            viewModel: .preview(),
            openPetAdding: {},
            openPetProfile: { _ in }
        )
    }
    .PreviewAppEnvironment()
}

#Preview("Пустой список") {
    NavigationStack {
        PetScreen(
            viewModel: .previewEmpty,
            openPetAdding: {},
            openPetProfile: { _ in }
        )
    }
    .PreviewAppEnvironment()
}

#Preview("Ошибка") {
    NavigationStack {
        PetScreen(
            viewModel: .previewError,
            openPetAdding: {},
            openPetProfile: { _ in }
        )
    }
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    NavigationStack {
        PetScreen(
            viewModel: .preview(),
            openPetAdding: {},
            openPetProfile: { _ in }
        )
    }
    .PreviewAppEnvironment(theme: .dark)
}
