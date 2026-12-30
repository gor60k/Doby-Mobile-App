struct ProfileNavigation {
    let openSettings: () -> Void
    let openPetAdding: () -> Void
    let openPetProfile: (Int) -> Void

    static let preview = ProfileNavigation(
        openSettings: {},
        openPetAdding: {},
        openPetProfile: { _ in }
    )
}
