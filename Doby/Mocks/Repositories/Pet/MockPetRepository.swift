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

    func uploadPetPhoto(_ input: PhotoInput, with petId: Int) async throws {
        if let fetchError { throw fetchError }
    }
}
