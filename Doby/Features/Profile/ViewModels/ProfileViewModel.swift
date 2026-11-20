import Foundation
import Observation

@MainActor
@Observable
final class ProfileViewModel: ViewModel {
    // MARK: - Зависимости
    private let userRepository: UserRepositoryProtocol
    private let petRepository: PetRepositoryProtocol

    // MARK: - Состояние
    let target: ProfileTarget
    private(set) var state: LoadState<ProfileContent> = .idle
    /// true, если показаны данные из кэша, а обновить их из сети не удалось
    private(set) var isStale = false

    var content: ProfileContent? {
        if case .loaded(let content) = state { return content }
        return nil
    }
    var user: User? { content?.user }

    // MARK: - Init
    init(
        userRepository: UserRepositoryProtocol,
        petRepository: PetRepositoryProtocol,
        target: ProfileTarget = .currentUser
    ) {
        self.userRepository = userRepository
        self.petRepository = petRepository
        self.target = target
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

        // 1. Сразу показываем то, что есть: либо уже загруженное, либо кэш
        if content == nil {
            if let cached = await cachedContent() {
                state = .loaded(cached)
            } else if showsLoading {
                state = .loading
            }
        }

        // 2. Актуализируем из сети
        do {
            let user = try await fetchUser()
            let pets = try await fetchPets()
            state = .loaded(ProfileContent(user: user, pets: pets))
            isStale = false
        } catch is CancellationError {
            // если ничего не показывали, возвращаемся к исходному состоянию
            if content == nil { state = previous }
        } catch {
            if content != nil {
                // есть что показать (кэш или прошлая загрузка), ошибку не показываем
                isStale = true
            } else {
                state = .error(error)
            }
        }
    }

    // MARK: - Источники данных
    private func cachedContent() async -> ProfileContent? {
        // кэш есть только для текущего пользователя
        guard case .currentUser = target,
              let user = await userRepository.cachedMe() else { return nil }
        let pets = petRepository.cachedPets() ?? []
        return ProfileContent(user: user, pets: pets)
    }

    private func fetchUser() async throws -> User {
        switch target {
        case .currentUser:
            return try await userRepository.getMe()
        case .user(let uuid):
            return try await userRepository.getUser(with: uuid)
        }
    }

    private func fetchPets() async throws -> [Pet] {
        try await petRepository.fetchPets()
    }
}
