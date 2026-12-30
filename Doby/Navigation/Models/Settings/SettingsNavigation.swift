struct SettingsNavigation {
    let openSettingsAppearance: () -> Void
    let openSettingsPrivacy: () -> Void
    let openSettingsNotifications: () -> Void

    static let preview = SettingsNavigation(
        openSettingsAppearance: {},
        openSettingsPrivacy: {},
        openSettingsNotifications: {}
    )
}
