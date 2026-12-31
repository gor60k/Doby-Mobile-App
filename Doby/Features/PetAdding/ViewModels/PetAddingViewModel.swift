import Foundation
import Observation
import PhotosUI
import SwiftUI
import UIKit

@MainActor
@Observable
final class PetAddingViewModel: ViewModel {

    static let maxPhotosCount = 10

    private let repository: PetRepositoryProtocol

    var form = PetAddingFormData()
    private(set) var draftPhotos: [ProcessedPhoto] = []
    private(set) var isProcessingPhotos = false

    var photoItems: [PhotoGalleryEditorItem] {
        draftPhotos.enumerated().map { index, photo in
            .local(id: photo.id, image: photo.image, isMain: index == 0)
        }
    }

    var warningTagsViewModel = PrimaryTagsViewModel(
        type: .warning,
        placeholder: "Например: аллергия"
    )

    var featureTagsViewModel = PrimaryTagsViewModel(
        type: .feature,
        placeholder: "Например: любит детей"
    )

    init(repository: PetRepositoryProtocol) {
        self.repository = repository
    }

    /// Проверяет обязательные поля формы перед отправкой.
    func validateForm(hasPhotos: Bool) -> PetError? {
        if form.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return .invalidName
        }
        if form.breedName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return .invalidBreed
        }
        if form.height <= 0 {
            return .invalidHeight
        }
        if form.weight <= 0 {
            return .invalidWeight
        }
        if !hasPhotos {
            return .missingPhotos
        }
        return nil
    }

    func addPhotos(from items: [PhotosPickerItem]) async {
        guard !isLoading else { return }
        let remainingSlots = max(0, Self.maxPhotosCount - draftPhotos.count)
        let limitedItems = Array(items.prefix(remainingSlots))
        guard !limitedItems.isEmpty, !isProcessingPhotos else { return }

        isProcessingPhotos = true
        clearActionError()
        defer { isProcessingPhotos = false }

        let processed = await PhotoImageProcessor.loadAndProcess(limitedItems)
        guard !Task.isCancelled else { return }

        guard !processed.isEmpty else {
            setActionError(PetError.photoUploadFailed)
            return
        }

        draftPhotos.append(contentsOf: processed)
    }

    func removePhoto(id: UUID) {
        guard !isLoading else { return }
        draftPhotos.removeAll { $0.id == id }
    }

    /// Возвращает true, если питомец успешно создан.
    func addPet() async -> Bool {
        // Фиксируем незавершённый ввод тегов перед отправкой.
        warningTagsViewModel.addTag()
        featureTagsViewModel.addTag()

        if let validationError = validateForm(hasPhotos: !draftPhotos.isEmpty) {
            setActionError(validationError)
            return false
        }

        // Сохраняем состояние формы на момент отправки.
        let formData = form
        let photos = draftPhotos.map(\.data)
        let warningTags = warningTagsViewModel.tags
        let featureTags = featureTagsViewModel.tags

        return await perform {
            guard !photos.isEmpty else {
                throw PetError.photoUploadFailed
            }

            let input = CreatePetInput(
                petType: formData.petType,
                uploadedPhotos: photos,
                name: formData.name.trimmingCharacters(in: .whitespacesAndNewlines),
                age: formData.age,
                gender: formData.petGender,
                height: formData.height,
                weight: formData.weight,
                breedName: formData.breedName.trimmingCharacters(in: .whitespacesAndNewlines),
                dietType: formData.dietType.trimmingCharacters(in: .whitespacesAndNewlines),
                dietPattern: formData.dietPattern.trimmingCharacters(in: .whitespacesAndNewlines),
                additionalInfo: formData.description.trimmingCharacters(in: .whitespacesAndNewlines),
                dietAdditionalInfo: formData.dietAdditionalInfo.trimmingCharacters(in: .whitespacesAndNewlines),
                warningTags: warningTags,
                specificTags: featureTags
            )

            _ = try await repository.createPet(input: input)
        }
    }
}

extension PetAddingViewModel {
    static var mock: PetAddingViewModel {
        PetAddingViewModel(repository: MockPetRepository())
    }

    static var previewFilled: PetAddingViewModel {
        let pet = PreviewFixtures.petVarya
        let viewModel = PetAddingViewModel(repository: MockPetRepository())
        viewModel.form = PetAddingFormData(pet: pet)
        viewModel.warningTagsViewModel = PrimaryTagsViewModel(
            type: .warning,
            placeholder: "Например: аллергия",
            tags: pet.warningTags
        )
        viewModel.featureTagsViewModel = PrimaryTagsViewModel(
            type: .feature,
            placeholder: "Например: любит детей",
            tags: pet.specificTags
        )
        return viewModel
    }
}
