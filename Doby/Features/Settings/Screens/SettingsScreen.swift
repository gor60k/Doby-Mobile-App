import SwiftUI

struct SettingsScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dsPalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var viewModel: SettingsViewModel
    @State private var isLogoutConfirmationPresented = false

    let settingsNavigation: SettingsNavigation

    private func requestLogout() {
        isLogoutConfirmationPresented = true
    }

    private func confirmLogout() {
        Task {
            await viewModel.logout()
        }
    }

    private func saveChanges() {
        Task {
            let didSave = await viewModel.updateUser()

            if didSave {
                dismiss()
            }
        }
    }

    private var actions: SettingsContentActions {
        .init(
            uploadPhotos: viewModel.uploadPhotos(from:),
            deletePhoto: viewModel.deletePhoto(id:),
            openAppearance: settingsNavigation.openSettingsAppearance,
            openPrivacy: settingsNavigation.openSettingsPrivacy,
            openNotifications: settingsNavigation.openSettingsNotifications,
            logout: requestLogout
        )
    }

    init(
        viewModel: SettingsViewModel,
        settingsNavigation: SettingsNavigation
    ) {
        _viewModel = State(initialValue: viewModel)
        self.settingsNavigation = settingsNavigation
    }

    var body: some View {
        ZStack {
            switch viewModel.loadable.state {
            case .idle, .loading:
                DSSettingsSkeletonView()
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
                        .padding(.top, DSSpacing.xs)
                    }

                    SettingsContentView(
                        form: $viewModel.form,
                        cities: viewModel.cities,
                        photoItems: viewModel.photoItems,
                        isUploadingPhotos: viewModel.isUploadingPhotos,
                        deletingPhotoItemIDs: viewModel.deletingPhotoItemIDs,
                        actions: actions
                    )
                }
                .animation(
                    DSMotion.resolved(DSMotion.standard, reduceMotion: reduceMotion),
                    value: viewModel.loadable.isStale
                )
                .transition(.opacity)

            case .error(let error):
                ContentUnavailableView {
                    Label("Не удалось загрузить настройки", systemImage: "exclamationmark.triangle")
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
        .dsCanvasBackground()
        .tint(palette.ink)
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Настройки")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .settingsToolbar(
            isSaveDisabled: !viewModel.loadable.isLoaded || viewModel.isLoading || viewModel.isMutatingPhotos,
            onSave: saveChanges
        )
        .task {
            await viewModel.loadIfNeeded()
        }
        .confirmationDialog(
            "Выйти из аккаунта?",
            isPresented: $isLogoutConfirmationPresented,
            titleVisibility: .visible
        ) {
            Button("Выйти", role: .destructive) {
                confirmLogout()
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Для повторного входа потребуется ввести логин и пароль.")
        }
        .errorAlert(for: viewModel)
    }
}

#Preview("Настройки") {
    NavigationStack {
        SettingsScreen(
            viewModel: .preview(),
            settingsNavigation: .preview
        )
    }
    .PreviewAppEnvironment()
}

#Preview("Ошибка") {
    NavigationStack {
        SettingsScreen(
            viewModel: .previewError,
            settingsNavigation: .preview
        )
    }
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    NavigationStack {
        SettingsScreen(
            viewModel: .preview(),
            settingsNavigation: .preview
        )
    }
    .PreviewAppEnvironment(theme: .dark)
}
