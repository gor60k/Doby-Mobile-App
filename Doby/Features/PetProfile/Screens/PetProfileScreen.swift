import SwiftUI

struct PetProfileScreen: View {
    private struct GalleryPresentation: Identifiable {
        let id = UUID()
        let initialPage: Int
    }

    @State private var viewModel: PetProfileViewModel
    @State private var galleryPresentation: GalleryPresentation?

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
            .dsSurfaceBackground()
            .task {
                if viewModel.pet != nil {
                    await viewModel.refresh()
                } else {
                    await viewModel.loadIfNeeded()
                }
            }
            .petProfileToolbar(onEdit: { openSettings(viewModel.petId) })
            .fullScreenCover(item: $galleryPresentation) { presentation in
                if let pet = viewModel.pet {
                    PrimaryGallary(
                        fullName: pet.name,
                        photos: ProfileGalleryPhotos.ordered(from: pet.photos),
                        initialPage: presentation.initialPage,
                        hidePhotoGallary: {
                            galleryPresentation = nil
                        }
                    )
                    .presentationBackground(.clear)
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded(let pet):
            ScrollView {
                PetProfileContentView(
                    pet: pet,
                    infoItems: viewModel.infoItems,
                    openSettings: { openSettings(pet.id) },
                    onPhotoTap: { index in
                        galleryPresentation = GalleryPresentation(initialPage: index)
                    }
                )
            }
            .ignoresSafeArea(edges: .top)
            .scrollIndicators(.hidden)
            .refreshable { await viewModel.refresh() }
        case .error(let error):
            ContentUnavailableView {
                Label("Не удалось загрузить профиль питомца", systemImage: "exclamationmark.triangle")
            } description: {
                Text(error.localizedDescription)
            } actions: {
                PrimaryButton(
                    title: "Повторить",
                    action: {
                        Task {
                            await viewModel.reload()
                        }
                    },
                    size: .medium
                )
                .frame(maxWidth: 200)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

#Preview("Собака") {
    NavigationStack {
        PetProfileScreen(
            viewModel: .preview(),
            openSettings: { _ in }
        )
    }
    .PreviewAppEnvironment()
}

#Preview("Кошка (Тёмная)") {
    NavigationStack {
        PetProfileScreen(
            viewModel: .preview(pet: PreviewFixtures.petMila),
            openSettings: { _ in }
        )
    }
    .PreviewAppEnvironment(theme: .dark)
}

#Preview("Ошибка") {
    NavigationStack {
        PetProfileScreen(
            viewModel: .previewError,
            openSettings: { _ in }
        )
    }
    .PreviewAppEnvironment()
}
