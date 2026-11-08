import Foundation
import Observation

@MainActor
@Observable
final class PetViewModel: ViewModel {
    private let repository: PetRepositoryProtocol

    private(set) var state: LoadState<PetContent> = .idle
    private(set) var actionError: Error?

    var content: PetContent? {
        if case .loaded(let content) = state { return content }
        return nil
    }

    var pets: [Pet] { content?.pets ?? [] }

    init(repository: PetRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - Loading
    func loadIfNeeded() async {
        guard case .idle = state else { return }
        await load(showsLoading: true)
    }

    func refresh() async {
        await load(showsLoading: false)
    }

    // MARK: - Actions
    func fetchPet(id: Int) async throws -> Pet {
        try await repository.fetchPet(with: id)
    }

    func deletePet(id: Int) async {
        do {
            try await repository.deletePet(id: id)
            let remaining = pets.filter { $0.id != id }
            state = .loaded(PetContent(pets: remaining))
        } catch is CancellationError {
            return
        } catch { actionError = error }
    }

    // MARK: - Private
    private func load(showsLoading: Bool) async {
        let previous = state
        if showsLoading { state = .loading }

        do {
            let pets = try await repository.fetchPets()
            state = .loaded(PetContent(pets: pets))
        } catch is CancellationError {
            state = previous
        } catch {
            if showsLoading {
                state = .error(error)
            } else {
                actionError = error
                state = previous
            }
        }
    }
}
