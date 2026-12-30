import SwiftUI

struct ProfileScreen: View {

    private struct QRPresentation: Identifiable {
        let id: String
        let imageURL: String?
    }

    private struct GalleryPresentation: Identifiable {
        let id = UUID()
        let initialPage: Int
    }

    // MARK: - Environment

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - ViewModels

    @State private var viewModel: ProfileViewModel
    @State private var ordersViewModel: ProfileOrdersViewModel

    // MARK: - State

    @Namespace private var galleryZoomNamespace
    @State private var qrPresentation: QRPresentation?
    @State private var galleryPresentation: GalleryPresentation?

    // MARK: - Dependencies

    let profileNavigation: ProfileNavigation

    // MARK: - Init

    init(
        viewModel: ProfileViewModel,
        ordersViewModel: ProfileOrdersViewModel,
        profileNavigation: ProfileNavigation
    ) {
        _viewModel = State(initialValue: viewModel)
        _ordersViewModel = State(initialValue: ordersViewModel)
        self.profileNavigation = profileNavigation
    }

    // MARK: - Body

    var body: some View {
        content
            .dsSurfaceBackground()
            .environment(\.userTarget, viewModel.target)
            .toolbar(
                viewModel.target.isCurrentUser ? .visible : .hidden,
                for: .tabBar
            )
            .profileToolbar(
                isCurrentUser: viewModel.target.isCurrentUser,
                onEditTap: profileNavigation.openSettings
            )
            .fullScreenCover(item: $qrPresentation) { presentation in
                ProfileQRScreen(
                    showQRSheet: Binding(
                        get: { qrPresentation != nil },
                        set: { isPresented in
                            if !isPresented {
                                qrPresentation = nil
                            }
                        }
                    ),
                    userUUID: presentation.id,
                    userImageURL: presentation.imageURL,
                    onScanCompleted: {
                        qrPresentation = nil
                    }
                )
            }
            .fullScreenCover(item: $galleryPresentation) { presentation in
                if let user = viewModel.user {
                    PrimaryGallary(
                        fullName: userDisplayName(for: user),
                        photos: ProfileGalleryPhotos.ordered(from: user.photos ?? []),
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
            .task {
                if viewModel.loadable.isLoaded {
                    await viewModel.refresh()
                } else {
                    await viewModel.loadIfNeeded()
                }
            }
    }

    private func openQRSheet() {
        guard let user = viewModel.user else { return }
        qrPresentation = QRPresentation(
            id: user.uuid,
            imageURL: ProfileGalleryPhotos.ordered(from: user.photos ?? []).first?.imageURL
        )
    }

    private func userDisplayName(for user: User) -> String {
        let parts = [user.firstName, user.lastName]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        if !parts.isEmpty {
            return parts.joined(separator: " ")
        }
        return user.username.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        ZStack {
            switch viewModel.loadable.state {

            case .idle, .loading:
                DSProfileSkeletonView()
                    .transition(.opacity)

            case .loaded(let profile):
                ProfileContentView(
                    user: profile.user,
                    pets: profile.pets,
                    orders: ordersViewModel.orders,
                    target: viewModel.target,
                    isStale: viewModel.loadable.isStale,
                    staleError: viewModel.loadable.staleError,
                    isRefreshing: viewModel.loadable.isRefreshing,
                    heroTransitionNamespace: galleryZoomNamespace,
                    profileNavigation: profileNavigation,
                    onPhotoTap: { index in
                        galleryPresentation = GalleryPresentation(initialPage: index)
                    },
                    onQRTap: openQRSheet,
                    onRefresh: {
                        await viewModel.refresh()
                    }
                )
                .transition(.opacity)

            case .error(let error):
                ContentUnavailableView {
                    Label("Не удалось загрузить профиль", systemImage: "exclamationmark.triangle")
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

#Preview("Мой профиль") {
    NavigationStack {
        ProfileScreen(
            viewModel: .preview(),
            ordersViewModel: .mock,
            profileNavigation: .preview
        )
    }
    .PreviewAppEnvironment()
}

#Preview("Чужой профиль") {
    NavigationStack {
        ProfileScreen(
            viewModel: .previewOtherUser,
            ordersViewModel: .mock,
            profileNavigation: .preview
        )
    }
    .PreviewAppEnvironment()
}

#Preview("Ошибка") {
    NavigationStack {
        ProfileScreen(
            viewModel: .previewError,
            ordersViewModel: .mock,
            profileNavigation: .preview
        )
    }
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    NavigationStack {
        ProfileScreen(
            viewModel: .preview(),
            ordersViewModel: .mock,
            profileNavigation: .preview
        )
    }
    .PreviewAppEnvironment(theme: .dark)
}
