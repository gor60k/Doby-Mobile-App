import SwiftUI

struct ProfileScreen: View {

    private struct QRPresentation: Identifiable {
        let id: String
        let imageURL: String?
    }

    // MARK: - ViewModels

    @State private var viewModel: ProfileViewModel
    @State private var ordersViewModel: ProfileOrdersViewModel

    // MARK: - State

    @State private var qrPresentation: QRPresentation?
    @State private var showPhotoGallery = false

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
            .fullScreenCover(isPresented: $showPhotoGallery) {
                if let user = viewModel.user {
                    PrimaryGallary(
                        fullName: user.username,
                        photos: ProfileHeaderView.orderedPhotos(from: user.photos ?? []),
                        hidePhotoGallary: {
                            showPhotoGallery = false
                        }
                    )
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
            imageURL: ProfileHeaderView.orderedPhotos(from: user.photos ?? []).first?.imageURL
        )
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        switch viewModel.loadable.state {

        case .idle, .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .loaded(let profile):
            ScrollView {
                ProfileContentView(
                    user: profile.user,
                    pets: profile.pets,
                    orders: ordersViewModel.orders,
                    target: viewModel.target,
                    isStale: viewModel.loadable.isStale,
                    profileNavigation: profileNavigation,
                    onPhotoTap: { showPhotoGallery = true },
                    onQRTap: openQRSheet
                )
            }
            .ignoresSafeArea(edges: .top)
            .scrollIndicators(.hidden)
            .refreshable {
                await viewModel.refresh()
            }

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
        }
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
