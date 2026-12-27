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

    @State private var currentPage = 0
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
            .dsCanvasBackground()
            .environment(\.userTarget, viewModel.target)
            .navigationTitle("Профиль")
            .navigationBarTitleDisplayMode(.inline)
            .scrollIndicators(.hidden)
            .toolbar(
                viewModel.target.isCurrentUser ? .visible : .hidden,
                for: .tabBar
            )
            .profileToolbar(
                isCurrentUser: viewModel.target.isCurrentUser,
                isQREnabled: viewModel.user != nil,
                onEditTap: profileNavigation.openSettings,
                onQRScanTap: openQRSheet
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
                        photos: user.photos ?? [],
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
            .refreshable {
                await viewModel.refresh()
            }
    }

    private func openQRSheet() {
        guard let user = viewModel.user else { return }
        qrPresentation = QRPresentation(
            id: user.uuid,
            imageURL: user.photos?.first(where: \.isMain)?.imageURL ?? user.photos?.first?.imageURL
        )
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        ScrollView {
            VStack(spacing: DSSpacing.sm) {
                staleWarning
                screenContent
            }
        }
    }

    @ViewBuilder
    private var screenContent: some View {
        switch viewModel.loadable.state {

        case .idle:
            EmptyView()

        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity)
                .padding(.top, DSSpacing.xxl)

        case .loaded(let profile):
            ProfileContentView(
                user: profile.user,
                pets: profile.pets,
                orders: ordersViewModel.orders,
                target: viewModel.target,
                profileNavigation: profileNavigation,
                onPhotoTap: { showPhotoGallery = true },
                currentPage: $currentPage
            )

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
            .padding(.top, DSSpacing.xxxl)
        }
    }

    // MARK: - Stale Warning

    @ViewBuilder
    private var staleWarning: some View {
        if viewModel.loadable.isStale {
            Label(
                "Не удалось обновить данные",
                systemImage: "exclamationmark.triangle"
            )
            .dsTextStyle(.caption1, color: DSColors.textSecondary)
            .padding(.horizontal, DSSpacing.sm)
            .padding(.vertical, DSSpacing.xs)
            .background(
                RoundedRectangle.ds(DSRadius.xs)
                    .fill(DSColors.bgGrouped)
            )
            .padding(.top, DSSpacing.xs)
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
