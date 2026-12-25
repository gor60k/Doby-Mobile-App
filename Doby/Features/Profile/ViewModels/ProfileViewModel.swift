import Observation

@MainActor
@Observable
final class ProfileViewModel: ViewModel {

    // MARK: - Dependencies

    private let userRepository: UserRepositoryProtocol
    private let petRepository: PetRepositoryProtocol

    // MARK: - State

    let target: ProfileTarget
    let loadable = LoadableState<ProfileContent>()

    var content: ProfileContent? {
        loadable.content
    }

    var user: User? {
        content?.user
    }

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

    // MARK: - Loading

    func loadIfNeeded() async {
        guard case .idle = loadable.state else { return }
        await refresh()
    }

    func refresh() async {
        await loadable.load(
            cached: {
                await self.cachedContent()
            },
            fetch: {
                let user = try await self.fetchUser()
                let pets = try await self.fetchPets(for: user)

                return ProfileContent(
                    user: user,
                    pets: pets
                )
            }
        )
    }

    // MARK: - Data Sources

    private func cachedContent() async -> ProfileContent? {
        guard case .currentUser = target,
              let user = await userRepository.cachedMe()
        else {
            return nil
        }

        let pets = await petRepository.cachedPets() ?? []

        return ProfileContent(
            user: user,
            pets: pets
        )
    }

    private func fetchUser() async throws -> User {
        switch target {
        case .currentUser:
            return try await userRepository.getMe()

        case .user(let uuid):
            return try await userRepository.getUser(with: uuid)
        }
    }

    private func fetchPets(for user: User) async throws -> [Pet] {
        switch target {
        case .currentUser:
            return try await petRepository.fetchPets()

        case .user:
            return user.pets ?? []
        }
    }
}
