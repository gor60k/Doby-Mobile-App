extension AppContainer {
    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel(
            authRepository: authRepository,
            userRepository: userRepository,
            userStorage: userStorage
        )
    }
}
