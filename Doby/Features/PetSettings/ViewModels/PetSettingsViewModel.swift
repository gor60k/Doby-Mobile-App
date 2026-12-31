import SwiftUI
import Foundation
import Observation
import PhotosUI

@MainActor
@Observable
final class PetSettingsViewModel: ViewModel {
    // MARK: - Constants

    static let maxPhotosCount = 10

    // MARK: - Dependencies

    private let petRepository: PetRepositoryProtocol
    private let petStorage: PetStorage

    // MARK: - Единая форма редактирования

    var form = PetSettingsForm()
    private var loadedFormSnapshot: PetSettingsForm?

    // MARK: - Child ViewModels

    var warningTagsViewModel = PrimaryTagsViewModel(
        type: .warning,
        placeholder: "Например: аллергия"
    )
    var featureTagsViewModel = PrimaryTagsViewModel(
        type: .feature,
        placeholder: "Например: любит детей"
    )

    // MARK: - Read-only данные питомца

    private(set) var pet: Pet?
    private(set) var photos: [Photo] = []
    private(set) var isUploadingPhotos = false
    private(set) var deletingPhotoIDs: Set<Int> = []

    // MARK: - Meta

    let petId: Int
    let ownerUUID: String

    private let baseURL = APIConstants.getImageBaseURL()

    var photoItems: [PhotoGalleryEditorItem] {
        photos.map { photo in
            .remote(
                id: photo.id,
                url: makePhotoURL(for: photo.imageURL),
                isMain: photo.isMain
            )
        }
    }

    var deletingPhotoItemIDs: Set<String> {
        Set(deletingPhotoIDs.map { "remote-\($0)" })
    }

    var isMutatingPhotos: Bool {
        isUploadingPhotos || !deletingPhotoIDs.isEmpty
    }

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

    func uploadPhotos(from items: [PhotosPickerItem]) async {
        guard pet != nil else { return }
        let remainingSlots = max(0, Self.maxPhotosCount - photos.count)
        let limitedItems = Array(items.prefix(remainingSlots))
        guard !limitedItems.isEmpty, !isMutatingPhotos else { return }

        isUploadingPhotos = true
        clearActionError()
        defer { isUploadingPhotos = false }

        let processedPhotos = await PhotoImageProcessor.loadAndProcess(limitedItems)
        guard !Task.isCancelled else { return }

        guard !processedPhotos.isEmpty else {
            setActionError(PetError.photoUploadFailed)
            return
        }

        for processed in processedPhotos {
            guard !Task.isCancelled else { return }
            do {
                let input = PhotoInput(
                    image: processed.data,
                    orderNumber: Photo.nextOrderNumber(for: photos),
                    isMain: photos.isEmpty
                )
                let updatedPhotos = try await petRepository.uploadPetPhoto(input, with: petId)
                applyPhotos(updatedPhotos)
            } catch {
                if AppError.isCancellation(error) {
                    return
                }
                setActionError(error)
                return
            }
        }
    }

    func deletePhoto(id: Int) async {
        guard pet != nil, !isUploadingPhotos, !deletingPhotoIDs.contains(id) else { return }

        deletingPhotoIDs.insert(id)
        clearActionError()
        defer { deletingPhotoIDs.remove(id) }

        do {
            let updatedPhotos = try await petRepository.deletePetPhoto(photoId: id, petId: petId)
            applyPhotos(updatedPhotos)
        } catch {
            if AppError.isCancellation(error) {
                return
            }
            setActionError(error)
        }
    }

    // MARK: - Приватные методы

    private func applyPet(_ pet: Pet, overwriteForm: Bool) {
        self.pet = pet
        applyPhotos(pet.photos)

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

    private func applyPhotos(_ rawPhotos: [Photo]) {
        let sorted = rawPhotos.sorted { $0.orderNumber < $1.orderNumber }
        if let mainIndex = sorted.firstIndex(where: \.isMain), mainIndex > 0 {
            var reordered = sorted
            let mainPhoto = reordered.remove(at: mainIndex)
            reordered.insert(mainPhoto, at: 0)
            photos = reordered
        } else {
            photos = sorted
        }
        pet?.photos = photos
    }

    private func makePhotoURL(for path: String) -> URL? {
        let trimmed = path.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return baseURL.appendingPathComponent(trimmed)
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
