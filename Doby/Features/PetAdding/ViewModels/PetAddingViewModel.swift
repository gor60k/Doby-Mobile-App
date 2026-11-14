import Foundation
import _PhotosUI_SwiftUI
import os
import Observation
import PhotosUI

@Observable
final class PetAddingViewModel: ViewModel {
    private let repository: PetRepositoryProtocol
    
    private(set) var state: LoadState<PetAddingFormData> = .idle
    
    var form: PetAddingFormData {
        get {
            if case .loaded(let data) = state { return data }
            return PetAddingFormData()
        }
        set {
            guard case .loaded = state else { return }
            state = .loaded(newValue)
        }
    }
    
    // MARK: - Обязательные поля
    var petType: PetType?
    var name: String = ""
    var age: Int = 0
    var breedName: String = ""
    
    var petGender: PetGender?
    
    // MARK: - высота и вес обязательные поля
    var height: Int?
    var weight: Int?
    var description: String = ""
    
    var dietType: String = ""
    var dietPattern: String = ""
    var dietAdditionalInfo: String = ""
    
    var selectedPhotoItems: [PhotosPickerItem] = []
    var selectedPhotosData: [Data] = []

    // MARK: - Обязательные теги
    var warningTagsViewModel = PrimaryTagsViewModel(
        type: .warning,
        placeholder: "Например: аллергия"
    )
    
    // MARK: - Обязательные теги
    var featureTagsViewModel = PrimaryTagsViewModel(
        type: .feature,
        placeholder: "Например: любит детей"
    )
    
    init(repository: PetRepositoryProtocol) {
        self.repository = repository
    }
    
    @MainActor
    func loadSelectedPhotos() async {
        selectedPhotosData = []

        for item in selectedPhotoItems {
            if let data = try? await item.loadTransferable(type: Data.self) {
                selectedPhotosData.append(data)
            }
        }
        
        print("Loaded photos count: \(selectedPhotosData.count)")
    }
    
    @MainActor
    func addPet() async {
        await loadSelectedPhotos()
        
        await perform {
            let input = CreatePetInput(
                petType: petType ?? .dog,
                uploadedPhotos: selectedPhotosData,
                name: name,
                age: age,
                gender: petGender ?? .male,
                height: height,
                weight: weight,
                breedName: breedName,
                dietType: dietType,
                dietPattern: dietPattern,
                additionalInfo: description,
                dietAdditionalInfo: dietAdditionalInfo,
                warningTags: warningTagsViewModel.tags,
                specificTags: featureTagsViewModel.tags
            )
            
            _ = try await repository.createPet(input: input)
        }
    }
    
    func loadIfNeeded() async {
        guard case .idle = state else {
            return
        }
        await load()
    }
    
    private func load(showsLoading: Bool = true) async {
        let previous = state
        if showsLoading { state = .loading }
        
        do {
            state = .loaded(PetAddingFormData())
        } catch is CancellationError {
            state = previous
        } catch {
            if case .loaded = previous, !showsLoading { state = previous }
            else { state = .error(error) }
        }
    }
}

extension PetAddingViewModel {
    static var mock: PetAddingViewModel {
        let repository = MockPetRepository()
        
        return PetAddingViewModel(repository: repository)
    }
}
