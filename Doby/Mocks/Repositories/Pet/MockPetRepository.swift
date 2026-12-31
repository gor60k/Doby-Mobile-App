final class MockPetRepository: PetRepositoryProtocol {
    private(set) var pets: [Pet]
    private let useCache: Bool
    private let fetchError: Error?

    init(
        pets: [Pet]? = nil,
        useCache: Bool = true,
        fetchError: Error? = nil
    ) {
        self.pets = pets ?? PreviewFixtures.pets
        self.useCache = useCache
        self.fetchError = fetchError
    }

    func createPet(input: CreatePetInput) async throws -> Pet {
        if let fetchError { throw fetchError }
        let created = Pet(
            id: (pets.map(\.id).max() ?? 0) + 1,
            petType: input.petType,
            ownerUUID: PreviewFixtures.currentUserUUID,
            name: input.name,
            age: input.age,
            gender: input.gender,
            height: input.height ?? 0,
            weight: input.weight ?? 0,
            breedName: input.breedName,
            dietType: input.dietType ?? "",
            dietPatterns: input.dietPattern ?? "",
            warningTags: input.warningTags,
            specificTags: input.specificTags,
            additionalInfo: input.additionalInfo ?? "",
            dietAdditionalInfo: input.dietAdditionalInfo ?? "",
            photos: []
        )
        pets.append(created)
        return created
    }

    func cachedPets() async -> [Pet]? {
        guard useCache else { return nil }
        return pets
    }

    func cachedPet(with petId: Int) async -> Pet? {
        guard useCache else { return nil }
        return pets.first(where: { $0.id == petId }) ?? pets.first
    }

    func fetchPets() async throws -> [Pet] {
        if let fetchError { throw fetchError }
        return pets
    }

    func fetchPet(with petId: Int) async throws -> Pet {
        if let fetchError { throw fetchError }
        if let pet = pets.first(where: { $0.id == petId }) ?? pets.first {
            return pet
        }
        throw AppError.notFound(message: "Питомец не найден")
    }

    func deletePet(id: Int) async throws {
        if let fetchError { throw fetchError }
        pets.removeAll { $0.id == id }
    }

    func updatePet(_ input: UpdatePetInput, with petId: Int) async throws {
        if let fetchError { throw fetchError }
    }

    @discardableResult
    func uploadPetPhoto(_ input: PhotoInput, with petId: Int) async throws -> [Photo] {
        if let fetchError { throw fetchError }
        guard let index = pets.firstIndex(where: { $0.id == petId }) else { return [] }
        var updatedPhotos = pets[index].photos
        let nextId = (updatedPhotos.map(\.id).max() ?? 0) + 1
        let newPhoto = Photo(
            id: nextId,
            imageURL: "",
            orderNumber: input.orderNumber,
            isMain: input.isMain || updatedPhotos.isEmpty
        )
        if newPhoto.isMain {
            updatedPhotos = updatedPhotos.map {
                Photo(id: $0.id, imageURL: $0.imageURL, orderNumber: $0.orderNumber, isMain: false)
            }
        }
        updatedPhotos.append(newPhoto)
        updatedPhotos.sort { $0.orderNumber < $1.orderNumber }
        pets[index].photos = updatedPhotos
        return updatedPhotos
    }

    @discardableResult
    func deletePetPhoto(photoId: Int, petId: Int) async throws -> [Photo] {
        if let fetchError { throw fetchError }
        guard let index = pets.firstIndex(where: { $0.id == petId }) else { return [] }
        let removedWasMain = pets[index].photos.first(where: { $0.id == photoId })?.isMain ?? false
        var updatedPhotos = pets[index].photos.filter { $0.id != photoId }
        updatedPhotos.sort { $0.orderNumber < $1.orderNumber }
        if removedWasMain, !updatedPhotos.isEmpty, !updatedPhotos.contains(where: \.isMain) {
            let first = updatedPhotos[0]
            updatedPhotos[0] = Photo(
                id: first.id,
                imageURL: first.imageURL,
                orderNumber: first.orderNumber,
                isMain: true
            )
        }
        pets[index].photos = updatedPhotos
        return updatedPhotos
    }
}
