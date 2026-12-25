import SwiftUI
import Foundation
import Observation

@Observable
final class PetSettingsViewModel: ViewModel {
    // MARK: - Dependencies
    private let petRepository: PetRepositoryProtocol
    private let petStorage: PetStorage
    
    // MARK: - Единая форма редактирования
    var form = PetSettingsForm()
    
    // MARK: - Child ViewModels
    let photoPickerViewModel = PrimaryPhotoPickerViewModel()
    var warningTagsViewModel = PrimaryTagsViewModel(
        type: .warning,
        placeholder: "Например: аллергия"
    )
    var featureTagsViewModel = PrimaryTagsViewModel(
        type: .feature,
        placeholder: "Например: любит детей"
    )
    
    // MARK: - Read-only данные питомца (URL фото, имя для title)
    private(set) var pet: Pet?
    var currentPhotoURL: URL?
    
    // MARK: - Meta
    let petId: Int
    let ownerUUID: String
    var isUploadingPhoto = false
    
    private let baseURL = APIConstants.getImageBaseURL()
    
    // MARK: - Initialization
    init(
        petRepository: PetRepositoryProtocol,
        petStorage: PetStorage,
        petId: Int,
        ownerUUID: String
    ) {
        self.petRepository = petRepository
        self.petStorage = petStorage
        self.petId = petId
        self.ownerUUID = ownerUUID
    }
    
    // MARK: - Публичные методы
    
    /// Загружает питомца и инициализирует форму
    func loadPet() async {
        if pet == nil, let cached = await petRepository.cachedPet(with: petId) {
            applyPet(cached)
        }

        await perform {
            let freshPet = try await petRepository.fetchPet(with: petId)
            self.applyPet(freshPet)
        }
    }
    
    /// Сохраняет изменения на сервер
    @discardableResult
    func updatePet() async -> Bool {
        // Синхронизируем теги из child ViewModels в форму перед отправкой
        form.warningTags = warningTagsViewModel.tags
        form.featureTags = featureTagsViewModel.tags
        
        return await perform {
            let input = form.toUpdateInput()
            try await petRepository.updatePet(input, with: petId)
        }
    }
    
    func uploadPhoto(_ data: Data) async {
        await perform {
            let input = PhotoInput(
                image: data,
                orderNumber: (pet?.photos.count ?? 0) + 1,
                isMain: pet?.photos.isEmpty ?? true
            )
            try await petRepository.uploadPetPhoto(input, with: petId)
            if let updatedPet = await petRepository.cachedPet(with: petId) {
                self.pet = updatedPet
                self.currentPhotoURL = self.makeCurrentPhotoURL(from: updatedPet)
            }
        }
    }
    
    // MARK: - Приватные методы
    private func applyPet(_ pet: Pet) {
        self.pet = pet
        self.form = PetSettingsForm(from: pet)
        self.currentPhotoURL = makeCurrentPhotoURL(from: pet)

        self.warningTagsViewModel = PrimaryTagsViewModel(
            type: .warning,
            placeholder: "Например: аллергия",
            tags: pet.warningTags
        )
        self.featureTagsViewModel = PrimaryTagsViewModel(
            type: .feature,
            placeholder: "Например: любит детей",
            tags: pet.specificTags
        )
    }

    private func makeCurrentPhotoURL(from pet: Pet) -> URL? {
        guard let photoPath = pet.photos.first(where: \.isMain)?.imageURL
              ?? pet.photos.first?.imageURL,
              !photoPath.isEmpty else { return nil }
        
        return baseURL.appendingPathComponent(photoPath)
    }
}
