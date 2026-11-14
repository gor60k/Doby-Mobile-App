import Observation
import _PhotosUI_SwiftUI
import PhotosUI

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
        get { error != nil }
        set { if !newValue { error = nil } }
    }

    init(repository: PetRepositoryProtocol) {
        self.repository = repository
    }

    /// Возвращает true, если питомец создан.
    @MainActor
    func addPet() async -> Bool {
        let photos = await loadPhotosData()

        await perform {
            let input = CreatePetInput(
                petType: form.petType,
                uploadedPhotos: photos,
                name: form.name,
                age: form.age,
                gender: form.petGender,
                height: form.height,
                weight: form.weight,
                breedName: form.breedName,
                dietType: form.dietType,
                dietPattern: form.dietPattern,
                additionalInfo: form.description,
                dietAdditionalInfo: form.dietAdditionalInfo,
                warningTags: warningTagsViewModel.tags,
                specificTags: featureTagsViewModel.tags
            )
            _ = try await repository.createPet(input: input)
        }

        return error == nil
    }

    private func loadPhotosData() async -> [Data] {
        var result: [Data] = []
        for item in selectedPhotoItems {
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
