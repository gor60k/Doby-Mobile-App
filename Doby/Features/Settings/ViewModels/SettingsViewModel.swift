import Foundation
import Observation

@MainActor
@Observable
final class SettingsViewModel: ViewModel {

    // MARK: - Dependencies

    private let authRepository: AuthRepositoryProtocol
    private let userRepository: UserRepositoryProtocol

    let photoPickerViewModel = PrimaryPhotoPickerViewModel()

    // MARK: - State

    let loadable = LoadableState<SettingsFormData>()
    private var loadedFormSnapshot: SettingsFormData?

    var form: SettingsFormData {
        get {
            loadable.content ?? SettingsFormData()
        }
        set {
            guard loadable.content != nil else { return }
            loadable.update(newValue)
        }
    }

    private(set) var cities: [City] = []
    private(set) var photoURL: URL?

    private var photosCount = 0

    private let baseURL = APIConstants.getImageBaseURL()

    private var hasUserEdits: Bool {
        guard let loadedFormSnapshot, let current = loadable.content else {
            return false
        }
        return current != loadedFormSnapshot
    }

    // MARK: - Init

    init(
        authRepository: AuthRepositoryProtocol,
        userRepository: UserRepositoryProtocol
    ) {
        self.authRepository = authRepository
        self.userRepository = userRepository
    }

    // MARK: - Public Methods

    func loadIfNeeded() async {
        guard case .idle = loadable.state else { return }
        await load()
    }

    func refresh() async {
        await load()
    }

    @discardableResult
    func updateUser() async -> Bool {
        guard let formData = loadable.content else { return false }

        let didSave = await perform {
            let input = UpdateUserInput(
                firstName: formData.firstName.nilIfEmpty,
                lastName: formData.lastName.nilIfEmpty,
                phone: formData.phone.nilIfEmpty,
                city: formData.selectedCityId,
                bio: formData.bio.trimmingCharacters(in: .whitespacesAndNewlines)
            )

            try await userRepository.updateMe(input)
        }

        if didSave {
            loadedFormSnapshot = formData
        }

        return didSave
    }

    func uploadPhoto(_ data: Data) async {
        let didUpload = await perform {
            let input = PhotoInput(
                image: data,
                orderNumber: photosCount + 1,
                isMain: true
            )

            let photos = try await userRepository.uploadPhoto(input)
            applyPhotos(photos)
        }

        if !didUpload {
            photoPickerViewModel.selectedPhotoImage = nil
        }
    }

    @discardableResult
    func logout() async -> Bool {
        await perform {
            try await authRepository.logout()
        }
    }

    // MARK: - Loading

    private func load() async {
        await loadable.load(
            cached: {
                await self.loadCachedSettings()
            },
            fetch: {
                try await self.fetchSettings()
            }
        )
    }

    private func loadCachedSettings() async -> SettingsFormData? {
        guard let cachedUser = await userRepository.cachedMe() else {
            return nil
        }

        if let cachedCities = await userRepository.cachedCities() {
            cities = cachedCities
        }
        applyPhotos(cachedUser.photos ?? [])

        let formData = SettingsFormData(user: cachedUser)
        if !hasUserEdits {
            loadedFormSnapshot = formData
            return formData
        }
        return loadable.content ?? formData
    }

    private func fetchSettings() async throws -> SettingsFormData {
        let user = try await userRepository.getMe()

        // Ошибка загрузки городов не должна ломать экран.
        do {
            cities = try await userRepository.getCities()
        } catch {
            if AppError.isCancellation(error) {
                throw error
            }
            // Оставляем предыдущий список городов.
        }

        applyPhotos(user.photos ?? [])

        let freshForm = SettingsFormData(user: user)
        if hasUserEdits, let editedForm = loadable.content {
            return editedForm
        }
        loadedFormSnapshot = freshForm
        return freshForm
    }

    // MARK: - Photos

    private func applyPhotos(_ photos: [Photo]) {
        photosCount = photos.count
        photoURL = makePhotoURL(from: photos)
    }

    private func makePhotoURL(from photos: [Photo]) -> URL? {
        guard let path = photos.first(where: { $0.isMain })?.imageURL
                ?? photos.first?.imageURL,
              !path.isEmpty else {
            return nil
        }

        return baseURL.appendingPathComponent(path)
    }
}

// MARK: - Preview

extension SettingsViewModel {
    static func preview(
        user: User? = nil,
        cities: [City]? = nil
    ) -> SettingsViewModel {
        let resolvedUser = user ?? PreviewFixtures.currentUser
        let resolvedCities = cities ?? PreviewFixtures.cities
        let viewModel = SettingsViewModel(
            authRepository: MockAuthRepository(),
            userRepository: MockUserRepository(user: resolvedUser, cities: resolvedCities)
        )
        viewModel.cities = resolvedCities
        viewModel.applyPhotos(resolvedUser.photos ?? [])
        let formData = SettingsFormData(user: resolvedUser)
        viewModel.loadedFormSnapshot = formData
        viewModel.loadable.update(formData)
        return viewModel
    }

    static var previewError: SettingsViewModel {
        let viewModel = SettingsViewModel(
            authRepository: MockAuthRepository(),
            userRepository: MockUserRepository(useCache: false, fetchError: AppError.noInternet)
        )
        viewModel.loadable.setError(AppError.noInternet)
        return viewModel
    }
}
