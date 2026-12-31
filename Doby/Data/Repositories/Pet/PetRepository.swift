import Foundation

@MainActor
final class PetRepository: PetRepositoryProtocol {
    private let api: PetAPIProtocol
    private let storage: PetStorage
    private let session: SessionService

    init(
        api: PetAPIProtocol,
        storage: PetStorage,
        session: SessionService
    ) {
        self.api = api
        self.storage = storage
        self.session = session
    }

    // MARK: - Кэш (без сети)

    func cachedPets() async -> [Pet]? {
        guard let ownerUUID = session.currentUserUUID else { return nil }
        return await storage.cachedPets(ownerUUID: ownerUUID)
    }

    func cachedPet(with petId: Int) async -> Pet? {
        await storage.cachedPet(id: petId)
    }

    // MARK: - Сеть (всегда ходит на бэкенд и обновляет кэш)

    func createPet(input: CreatePetInput) async throws -> Pet {
        let request = PetMapper.mapToRequest(from: input)
        let response = try await api.create(request)
        let pet = PetMapper.mapToDomain(from: response)

        try await storage.update(pet)
        return pet
    }

    func fetchPets() async throws -> [Pet] {
        guard let ownerUUID = session.currentUserUUID else { throw PetError.notAuthorized }

        let response = try await api.fetchAll(from: ownerUUID)
        let pets = PetMapper.mapToDomain(from: response)

        storage.start(ownerUUID: ownerUUID)
        try await storage.set(pets, ownerUUID: ownerUUID)

        return pets
    }

    func fetchPet(with petId: Int) async throws -> Pet {
        guard let ownerUUID = session.currentUserUUID else { throw PetError.notAuthorized }

        let response = try await api.fetchPet(with: petId, from: ownerUUID)
        let pet = PetMapper.mapToDomain(from: response)

        try await storage.update(pet)

        return pet
    }

    func deletePet(id: Int) async throws {
        _ = try await api.delete(id)
        try await storage.remove(id: id)
    }

    func updatePet(_ input: UpdatePetInput, with petId: Int) async throws {
        let request = UpdatePetMapper.mapToRequest(from: input)
        let response = try await api.updatePet(request, with: petId)
        let pet = PetMapper.mapToDomain(from: response)

        try await storage.update(pet)
    }

    @discardableResult
    func uploadPetPhoto(_ input: PhotoInput, with petId: Int) async throws -> [Photo] {
        let request = PetPhotoMapper.mapToRequest(from: input)
        let response = try await api.uploadPetPhoto(request, with: petId)
        let petPhoto = PetPhotoMapper.mapToDomain(from: response)

        let updatedPet = try await storage.patch(with: petId) { pet in
            var photos = pet.photos.filter { $0.id != petPhoto.id }
            if petPhoto.isMain {
                photos = photos.map {
                    Photo(
                        id: $0.id,
                        imageURL: $0.imageURL,
                        orderNumber: $0.orderNumber,
                        isMain: false
                    )
                }
            }
            photos.append(petPhoto)
            photos.sort { $0.orderNumber < $1.orderNumber }
            pet.photos = photos
        }

        return updatedPet?.photos ?? [petPhoto]
    }

    @discardableResult
    func deletePetPhoto(photoId: Int, petId: Int) async throws -> [Photo] {
        _ = try await api.deletePetPhoto(photoId: photoId)

        let updatedPet = try await storage.patch(with: petId) { pet in
            let removedWasMain = pet.photos.first(where: { $0.id == photoId })?.isMain ?? false
            var photos = pet.photos.filter { $0.id != photoId }
            photos.sort { $0.orderNumber < $1.orderNumber }
            if removedWasMain, !photos.isEmpty, !photos.contains(where: \.isMain) {
                let first = photos[0]
                photos[0] = Photo(
                    id: first.id,
                    imageURL: first.imageURL,
                    orderNumber: first.orderNumber,
                    isMain: true
                )
            }
            pet.photos = photos
        }

        return updatedPet?.photos ?? []
    }
}
