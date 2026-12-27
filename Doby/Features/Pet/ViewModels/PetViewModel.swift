import Foundation
import Observation

@MainActor
@Observable
final class PetViewModel: ViewModel {

    // MARK: - Dependencies

    private let repository: PetRepositoryProtocol

    // MARK: - State

    let loadable = LoadableState<PetContent>()

    var content: PetContent? {
        loadable.content
    }

    var pets: [Pet] {
        content?.pets ?? []
    }

    // MARK: - Init

    init(repository: PetRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - Loading

    func loadIfNeeded() async {
        guard case .idle = loadable.state else { return }
        await refresh()
    }

    func refresh() async {
        await loadable.load(
            cached: {
                guard let pets = await self.repository.cachedPets() else { return nil }
                return PetContent(pets: pets)
            },
            fetch: {
                let pets = try await self.repository.fetchPets()
                return PetContent(pets: pets)
            }
        )
    }

    // MARK: - Actions

    func fetchPet(id: Int) async throws -> Pet {
        try await repository.fetchPet(with: id)
    }

    func deletePet(id: Int) async {
        await perform {
            try await self.repository.deletePet(id: id)

            let remaining = self.pets.filter {
                $0.id != id
            }

            self.loadable.update(
                PetContent(pets: remaining)
            )
        }
    }
}

// MARK: - Preview

extension PetViewModel {
    static func preview(pets: [Pet]? = nil) -> PetViewModel {
        let resolvedPets = pets ?? PreviewFixtures.pets
        let viewModel = PetViewModel(repository: MockPetRepository(pets: resolvedPets))
        viewModel.loadable.update(PetContent(pets: resolvedPets))
        return viewModel
    }

    static var previewEmpty: PetViewModel {
        preview(pets: [])
    }

    static var previewError: PetViewModel {
        let viewModel = PetViewModel(
            repository: MockPetRepository(
                pets: [],
                useCache: false,
                fetchError: AppError.noInternet
            )
        )
        viewModel.loadable.setError(AppError.noInternet)
        return viewModel
    }
}
