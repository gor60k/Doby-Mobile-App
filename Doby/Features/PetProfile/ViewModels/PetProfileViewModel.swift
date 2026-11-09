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

    var pet: Pet? {
        if case .loaded(let pet) = state { return pet }
        return nil
    }

    var infoItems: [PetProfileInfoItem] { [] }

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

    func refresh() async {
        await load(showsLoading: false)
    }

    // MARK: - Загрузка
    private func load(showsLoading: Bool = true) async {
        let previous = state
        if showsLoading { state = .loading }

        do {
            state = .loaded(try await petRepository.fetchPet(with: petId))
        } catch is CancellationError {
            state = previous
        } catch {
            if case .loaded = previous, !showsLoading { state = previous }
            else { state = .error(error) }
        }
    }
}
