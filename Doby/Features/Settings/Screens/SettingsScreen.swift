import SwiftUI
import PhotosUI

struct SettingsScreen: View {

    @Environment(ProfileRouter.self) private var router
    @Environment(AppContainer.self) private var appContainer

    @State private var viewModel: SettingsViewModel

    private var sessionService: SessionService {
        appContainer.sessionService
    }

    let settingsNavigation: SettingsNavigation

    private func logout() {
        Task {
            await viewModel.logout()

            if viewModel.actionError == nil {
                sessionService.setAuthenticated(false)
            }
        }
    }

    private func saveChanges() {
        Task {
            await viewModel.updateUser()

            if viewModel.actionError == nil {
                router.pop()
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
            case .idle:
                Text("Не загружен экран")
                    .frame(maxWidth: .infinity)
                    .padding()

            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(.top, 40)

            case .loaded:
                SettingsContentView(
                    form: $viewModel.form,
                    cities: viewModel.cities,
                    photoURL: viewModel.photoURL,
                    photoPickerViewModel: viewModel.photoPickerViewModel,
                    actions: actions
                )

            case .error(let error):
                Text(error.localizedDescription)
                    .frame(maxWidth: .infinity)
                    .padding()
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
        }
        .settingsToolbar(onSave: saveChanges)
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
