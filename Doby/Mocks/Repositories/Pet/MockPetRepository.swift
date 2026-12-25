final class MockPetRepository: PetRepositoryProtocol {

    private(set) var pets: [Pet] = []

    init() {}

    func createPet(input: CreatePetInput) async throws -> Pet {
        Self.samplePet
    }

    func cachedPets() async -> [Pet]? {
        [Self.samplePet]
    }

    func cachedPet(with petId: Int) async -> Pet? {
        Self.samplePet
    }

    func fetchPets() async throws -> [Pet] {
        [Self.samplePet]
    }

    func fetchPet(with petId: Int) async throws -> Pet {
        Self.samplePet
    }

    func deletePet(id: Int) async throws {}

    func updatePet(_ input: UpdatePetInput, with petId: Int) async throws {}

    func uploadPetPhoto(_ input: PhotoInput, with petId: Int) async throws {}

    private static var samplePet: Pet {
        Pet(
            id: 0,
            petType: .dog,
            ownerUUID: "",
            name: "",
            age: 0,
            gender: .female,
            height: 0,
            weight: 0,
            breedName: "",
            dietType: "",
            dietPatterns: "",
            warningTags: [],
            specificTags: [],
            additionalInfo: "",
            dietAdditionalInfo: "",
            photos: []
        )
    }
}
