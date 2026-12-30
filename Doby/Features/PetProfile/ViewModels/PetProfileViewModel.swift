import Foundation
import Observation

@MainActor
@Observable
final class PetProfileViewModel: ViewModel {
    // MARK: - Зависимости
    private let petRepository: PetRepositoryProtocol

    // MARK: - Состояние
    let petId: Int
    private(set) var state: LoadState<Pet> = .idle
    private var loadGeneration: UInt64 = 0

    var pet: Pet? {
        if case .loaded(let pet) = state { return pet }
        return nil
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
        guard case .idle = state else { return }
        await load()
    }

    func reload() async {
        await load(showsLoading: true)
    }

    func refresh() async {
        await load(showsLoading: false)
    }

    // MARK: - Загрузка
    private func load(showsLoading: Bool = true) async {
        loadGeneration &+= 1
        let generation = loadGeneration
        let previous = state

        if showsLoading {
            if let cached = await petRepository.cachedPet(with: petId) {
                guard generation == loadGeneration else { return }
                state = .loaded(cached)
            } else {
                guard generation == loadGeneration else { return }
                state = .loading
            }
        }

        do {
            let freshPet = try await petRepository.fetchPet(with: petId)
            try Task.checkCancellation()
            guard generation == loadGeneration else { return }
            state = .loaded(freshPet)
        } catch {
            guard generation == loadGeneration else { return }

            if AppError.isCancellation(error) {
                if case .loading = state {
                    if case .loading = previous {
                        state = .idle
                    } else {
                        state = previous
                    }
                }
                return
            }

            if case .loaded = state {
                return
            }
            if case .loaded = previous, !showsLoading {
                state = previous
            } else {
                state = .error(AppError.userFacingError(from: error))
            }
        }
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
        viewModel.state = .loaded(resolvedPet)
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
        viewModel.state = .error(AppError.noInternet)
        return viewModel
    }
}
