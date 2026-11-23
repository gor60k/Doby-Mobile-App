import SwiftUI

struct ProfileScreen: View {

    // MARK: - ViewModels

    @State private var viewModel: ProfileViewModel
    @State private var ordersViewModel: ProfileOrdersViewModel

    // MARK: - State

    @State private var currentPage = 1
    @State private var showQRSheet = false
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
            .navigationTitle("Профиль")
            .navigationBarTitleDisplayMode(.inline)
            .scrollIndicators(.hidden)
            .toolbar(
                viewModel.target.isCurrentUser ? .visible : .hidden,
                for: .tabBar
            )
            .profileToolbar(
                isCurrentUser: viewModel.target.isCurrentUser,
                onEditTap: profileNavigation.openSettings,
                onQRScanTap: { showQRSheet = true }
            )
            .fullScreenCover(isPresented: $showQRSheet) {
                if let user = viewModel.user {
                    ProfileQRScreen(
                        showQRSheet: $showQRSheet,
                        userUUID: user.uuid,
                        userImageURL: user.photos?.first?.imageURL,
                        onScanCompleted: {
                            showQRSheet = false
                        }
                    )
                }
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
                await viewModel.loadIfNeeded()
            }
            .refreshable {
                await viewModel.refresh()
            }
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        ScrollView {
            VStack(spacing: 12) {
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
                .padding(.top, 40)

        case .loaded(let profile):
            ProfileContentView(
                user: profile.user,
                orders: ordersViewModel.orders,
                taget: viewModel.target,
                profileNavigation: profileNavigation,
                onPhotoTap: { showPhotoGallery = true },
                currentPage: $currentPage
            )

        case .error(let error):
            ContentUnavailableView(
                "Не удалось загрузить профиль",
                systemImage: "exclamationmark.triangle",
                description: Text(error.localizedDescription)
            )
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
            .font(.caption)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
    }
}
