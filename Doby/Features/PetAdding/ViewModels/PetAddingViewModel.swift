import Foundation
import Observation
import PhotosUI
import SwiftUI
import UIKit

@MainActor
@Observable
final class PetAddingViewModel: ViewModel {

    private let repository: PetRepositoryProtocol

    var form = PetAddingFormData()
    var selectedPhotoItems: [PhotosPickerItem] = []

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

    /// Возвращает true, если питомец успешно создан.
    func addPet() async -> Bool {
        // Фиксируем незавершённый ввод тегов перед отправкой.
        warningTagsViewModel.addTag()
        featureTagsViewModel.addTag()

        if let validationError = validateForm(hasPhotos: !selectedPhotoItems.isEmpty) {
            setActionError(validationError)
            return false
        }

        // Сохраняем состояние формы на момент отправки.
        let formData = form
        let selectedPhotoItems = selectedPhotoItems
        let warningTags = warningTagsViewModel.tags
        let featureTags = featureTagsViewModel.tags

        return await perform {
            let photos = await loadPhotosData(from: selectedPhotoItems)
            try Task.checkCancellation()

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

    private func loadPhotosData(
        from items: [PhotosPickerItem]
    ) async -> [Data] {
        var result: [Data] = []

        for item in items {
            guard let rawData = try? await item.loadTransferable(type: Data.self) else {
                continue
            }
            if let compressed = Self.compressImageData(rawData) {
                result.append(compressed)
            }
        }

        return result
    }

    private static func compressImageData(_ data: Data) -> Data? {
        guard let image = UIImage(data: data) else { return nil }

        let maxDimension: CGFloat = 1200
        let originalSize = image.size
        guard originalSize.width > 0, originalSize.height > 0 else { return nil }

        let scale = min(
            maxDimension / originalSize.width,
            maxDimension / originalSize.height,
            1
        )
        let targetSize = CGSize(
            width: originalSize.width * scale,
            height: originalSize.height * scale
        )

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }

        return resized.jpegData(compressionQuality: 0.6)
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
