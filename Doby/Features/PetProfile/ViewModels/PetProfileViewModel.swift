import Foundation
import Observation

@MainActor
@Observable
final class PetProfileViewModel: ViewModel {
    // MARK: - Зависимости
    private let petRepository: PetRepositoryProtocol

    // MARK: - Состояние
    let petId: Int
    let loadable = LoadableState<Pet>()

    var state: LoadState<Pet> {
        loadable.state
    }

    var pet: Pet? {
        loadable.content
    }

    var infoItems: [PetProfileInfoItem] {
        guard let pet else { return [] }
        return [
            .weight(pet.weight),
            .height(pet.height)
        ]
    }

    // MARK: - Init
    init(petRepository: PetRepositoryProtocol, petId: Int) {
        self.petRepository = petRepository
        self.petId = petId
    }

    // MARK: - Публичные методы
    func loadIfNeeded() async {
        guard case .idle = loadable.state else { return }
        await load(useCache: true)
    }

    func reload() async {
        await load(useCache: true)
    }

    func refresh() async {
        await load(useCache: false)
    }

    // MARK: - Загрузка
    private func load(useCache: Bool) async {
        await loadable.load(
            cached: useCache ? { await self.petRepository.cachedPet(with: self.petId) } : nil,
            fetch: { try await self.petRepository.fetchPet(with: self.petId) }
        )
    }
}

// MARK: - Preview

extension PetProfileViewModel {
    static func preview(pet: Pet? = nil) -> PetProfileViewModel {
        let resolvedPet = pet ?? PreviewFixtures.petVarya
        let viewModel = PetProfileViewModel(
            petRepository: MockPetRepository(pets: [resolvedPet]),
            petId: resolvedPet.id
        )
        viewModel.loadable.update(resolvedPet)
        return viewModel
    }

    static var previewError: PetProfileViewModel {
        let viewModel = PetProfileViewModel(
            petRepository: MockPetRepository(
                pets: [],
                useCache: false,
                fetchError: AppError.noInternet
            ),
            petId: PreviewFixtures.petVarya.id
        )
        viewModel.loadable.setError(AppError.noInternet)
        return viewModel
    }
}
