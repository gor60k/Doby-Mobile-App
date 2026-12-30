import SwiftUI

struct PetProfileScreen: View {
    private struct GalleryPresentation: Identifiable {
        let id = UUID()
        let initialPage: Int
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Namespace private var galleryZoomNamespace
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
                        usesZoomTransition: true,
                        hidePhotoGallary: {
                            galleryPresentation = nil
                        }
                    )
                    .presentationBackground(.clear)
                    .navigationTransition(.zoom(sourceID: "heroGallery", in: galleryZoomNamespace))
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        ZStack {
            switch viewModel.loadable.state {
            case .idle, .loading:
                DSProfileSkeletonView()
                    .transition(.opacity)
            case .loaded(let pet):
                PetProfileContentView(
                    pet: pet,
                    infoItems: viewModel.infoItems,
                    isStale: viewModel.loadable.isStale,
                    staleError: viewModel.loadable.staleError,
                    isRefreshing: viewModel.loadable.isRefreshing,
                    heroTransitionNamespace: galleryZoomNamespace,
                    openSettings: { openSettings(pet.id) },
                    onPhotoTap: { index in
                        galleryPresentation = GalleryPresentation(initialPage: index)
                    },
                    onRefresh: {
                        await viewModel.refresh()
                    }
                )
                .transition(.opacity)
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
                .transition(.opacity)
            }
        }
        .animation(
            DSMotion.resolved(DSMotion.standard, reduceMotion: reduceMotion),
            value: viewModel.loadable.phase
        )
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
