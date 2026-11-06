import Foundation
import Observation

@MainActor
@Observable
final class SettingsViewModel: ViewModel {
    // MARK: - Зависимости
    private let authRepository: AuthRepositoryProtocol
    private let userRepository: UserRepositoryProtocol
    private let userStorage: UserStorage

    let photoPickerViewModel = PrimaryPhotoPickerViewModel()

    // MARK: - Состояние
    private(set) var state: LoadState<SettingsFormData> = .idle

    /// Редактируемые поля — единственный источник правды, живут внутри .loaded
    var form: SettingsFormData {
        get {
            if case .loaded(let data) = state { return data }
            return SettingsFormData()
        }
        set {
            guard case .loaded = state else { return }
            state = .loaded(newValue)
        }
    }

    // Справочные данные, не являются полями пользователя
    private(set) var cities: [City] = []
    private(set) var photoURL: URL?
    private var photosCount = 0

    private let baseURL = APIConstants.getImageBaseURL()

    // init без изменений
    init(
        authRepository: AuthRepositoryProtocol,
        userRepository: UserRepositoryProtocol,
        userStorage: UserStorage
    ) {
        self.authRepository = authRepository
        self.userRepository = userRepository
        self.userStorage = userStorage
    }

    // MARK: - Публичные методы
    func loadIfNeeded() async {
        guard case .idle = state else { return }
        await load()
    }

    func refresh() async {
        await load(showsLoading: false)
    }

    func updateUser() async {
        await perform {
            let input = UpdateUserInput(
                firstName: form.firstName.nilIfEmpty,
                lastName: form.lastName.nilIfEmpty,
                phone: form.phone.nilIfEmpty,
                city: form.selectedCityId,
                bio: form.bio.nilIfEmpty
            )
            try await userRepository.updateMe(input)
        }
    }

    func uploadPhoto(_ data: Data) async {
        await perform {
            let input = PhotoInput(
                image: data,
                orderNumber: photosCount + 1,
                isMain: photosCount == 0
            )
            try await userRepository.uploadPhoto(input)
            if let user = userStorage.user { applyPhotos(from: user) }
        }
    }

    func logout() async {
        await perform { try await authRepository.logout() }
    }

    // MARK: - Загрузка
    private func load(showsLoading: Bool = true) async {
        let previous = state
        if showsLoading { state = .loading }

        do {
            async let user = userRepository.getMe()
            async let cities = userRepository.getCities()
            let (loadedUser, loadedCities) = try await (user, cities)

            self.cities = loadedCities
            applyPhotos(from: loadedUser)
            state = .loaded(SettingsFormData(user: loadedUser))
        } catch is CancellationError {
            state = previous
        } catch {
            if case .loaded = previous, !showsLoading { state = previous }
            else { state = .error(error) }
        }
    }

    private func applyPhotos(from user: User) {
        photoURL = makePhotoURL(from: user)
        photosCount = user.photos?.count ?? 0
    }

    private func makePhotoURL(from user: User) -> URL? {
        guard let path = user.photos?.first(where: { $0.isMain })?.imageURL
                ?? user.photos?.first?.imageURL,
              !path.isEmpty else { return nil }
        return baseURL.appendingPathComponent(path)
    }
}
