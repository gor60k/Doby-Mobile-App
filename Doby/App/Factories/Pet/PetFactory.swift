extension AppContainer {
    // MARK: - PetView
    func makePetViewModel() -> PetViewModel {
        PetViewModel(repository: petRepository)
    }
    
    // MARK: - PetAdding
    func makePetAddingViewModel() -> PetAddingViewModel {
        PetAddingViewModel(repository: petRepository)
    }
    
    // MARK: - PetProfile
    func makePetProfileViewModel(petId: Int) -> PetProfileViewModel {
        PetProfileViewModel(
            petRepository: petRepository,
            petId: petId
        )
    }
    
    func makePetSettingsViewModel(petId: Int, ownerUUID: String) -> PetSettingsViewModel {
        PetSettingsViewModel(
            petRepository: petRepository,
            petStorage: petStorage,
            petId: petId,
            ownerUUID: ownerUUID
        )
    }
}
