import SwiftUI
import Foundation
import Observation

@MainActor
@Observable
final class PetSettingsViewModel: ViewModel {
    // MARK: - Dependencies
    private let petRepository: PetRepositoryProtocol
    private let petStorage: PetStorage
    
    // MARK: - Единая форма редактирования
    var form = PetSettingsForm()
    private var loadedFormSnapshot: PetSettingsForm?
    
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
    
    private let baseURL = APIConstants.getImageBaseURL()

    private var hasUserEdits: Bool {
        guard let loadedFormSnapshot else { return false }
        var current = form
        current.warningTags = warningTagsViewModel.tags
        current.featureTags = featureTagsViewModel.tags
        return current != loadedFormSnapshot
            || !warningTagsViewModel.input.isEmpty
            || !featureTagsViewModel.input.isEmpty
    }
    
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
            applyPet(cached, overwriteForm: true)
        }

        await perform {
            let freshPet = try await petRepository.fetchPet(with: petId)
            self.applyPet(freshPet, overwriteForm: !self.hasUserEdits)
        }
    }
    
    /// Сохраняет изменения на сервер
    @discardableResult
    func updatePet() async -> Bool {
        // Фиксируем незавершённый ввод тегов перед отправкой
        warningTagsViewModel.addTag()
        featureTagsViewModel.addTag()

        // Синхронизируем теги из child ViewModels в форму перед отправкой
        form.warningTags = warningTagsViewModel.tags
        form.featureTags = featureTagsViewModel.tags
        
        let didSave = await perform {
            let input = form.toUpdateInput()
            try await petRepository.updatePet(input, with: petId)
        }

        if didSave {
            loadedFormSnapshot = form
        }

        return didSave
    }
    
    func uploadPhoto(_ data: Data) async {
        let didUpload = await perform {
            let input = PhotoInput(
                image: data,
                orderNumber: (pet?.photos.count ?? 0) + 1,
                isMain: true
            )
            try await petRepository.uploadPetPhoto(input, with: petId)
            if let updatedPet = await petRepository.cachedPet(with: petId) {
                self.pet = updatedPet
                self.currentPhotoURL = self.makeCurrentPhotoURL(from: updatedPet)
            }
        }

        if !didUpload {
            photoPickerViewModel.selectedPhotoImage = nil
        }
    }
    
    // MARK: - Приватные методы
    private func applyPet(_ pet: Pet, overwriteForm: Bool) {
        self.pet = pet
        self.currentPhotoURL = makeCurrentPhotoURL(from: pet)

        guard overwriteForm else { return }

        let newForm = PetSettingsForm(from: pet)
        self.form = newForm
        self.loadedFormSnapshot = newForm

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

// MARK: - Preview

extension PetSettingsViewModel {
    static func preview(pet: Pet? = nil) -> PetSettingsViewModel {
        let resolvedPet = pet ?? PreviewFixtures.petVarya
        let repository = MockPetRepository(pets: [resolvedPet])
        let container = AppContainer.makePreview(petRepository: repository)
        let viewModel = PetSettingsViewModel(
            petRepository: repository,
            petStorage: container.petStorage,
            petId: resolvedPet.id,
            ownerUUID: resolvedPet.ownerUUID
        )
        viewModel.applyPet(resolvedPet, overwriteForm: true)
        return viewModel
    }
}
