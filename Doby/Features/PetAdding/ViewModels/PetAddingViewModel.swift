import Foundation
import Observation
import PhotosUI
import SwiftUI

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

    var isErrorPresented: Bool {
        get { actionError != nil }
        set {
            if !newValue {
                clearActionError()
            }
        }
    }

    init(repository: PetRepositoryProtocol) {
        self.repository = repository
    }

    /// Возвращает true, если питомец успешно создан.
    func addPet() async -> Bool {
        // Сохраняем состояние формы на момент отправки.
        let formData = form
        let selectedPhotoItems = selectedPhotoItems
        let warningTags = warningTagsViewModel.tags
        let featureTags = featureTagsViewModel.tags

        return await perform {
            let photos = await loadPhotosData(from: selectedPhotoItems)
            try Task.checkCancellation()

            let input = CreatePetInput(
                petType: formData.petType,
                uploadedPhotos: photos,
                name: formData.name,
                age: formData.age,
                gender: formData.petGender,
                height: formData.height,
                weight: formData.weight,
                breedName: formData.breedName,
                dietType: formData.dietType,
                dietPattern: formData.dietPattern,
                additionalInfo: formData.description,
                dietAdditionalInfo: formData.dietAdditionalInfo,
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
            if let data = try? await item.loadTransferable(type: Data.self) {
                result.append(data)
            }
        }

        return result
    }
}

extension PetAddingViewModel {
    static var mock: PetAddingViewModel {
        PetAddingViewModel(repository: MockPetRepository())
    }
}
