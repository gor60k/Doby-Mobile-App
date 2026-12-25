import SwiftUI

struct SettingsScreen: View {

    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: SettingsViewModel

    let settingsNavigation: SettingsNavigation

    private func logout() {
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
            uploadPhoto: viewModel.uploadPhoto(_:),
            openAppearance: settingsNavigation.openSettingsAppearance,
            openPrivacy: settingsNavigation.openSettingsPrivacy,
            openNotifications: settingsNavigation.openSettingsNotifications,
            logout: logout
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
        Group {
            switch viewModel.loadable.state {
            case .idle, .loading:
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

            case .loaded:
                SettingsContentView(
                    form: $viewModel.form,
                    cities: viewModel.cities,
                    photoURL: viewModel.photoURL,
                    photoPickerViewModel: viewModel.photoPickerViewModel,
                    actions: actions
                )

            case .error(let error):
                ContentUnavailableView {
                    Label("Не удалось загрузить настройки", systemImage: "exclamationmark.triangle")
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
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Настройки")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            Button("Выйти") {
                logout()
            }
            .disabled(viewModel.isLoading)
        }
        .settingsToolbar(
            isSaveDisabled: !viewModel.loadable.isLoaded || viewModel.isLoading,
            onSave: saveChanges
        )
        .task {
            await viewModel.loadIfNeeded()
        }
        .errorAlert(
            Binding(
                get: {
                    viewModel.actionError
                },
                set: { newValue in
                    if newValue == nil {
                        viewModel.clearActionError()
                    }
                }
            )
        )
    }
}
