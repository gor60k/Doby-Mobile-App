import Foundation
import Observation
import PhotosUI
import SwiftUI

@MainActor
@Observable
final class SettingsViewModel: ViewModel {

    // MARK: - Constants

    static let maxPhotosCount = 10

    // MARK: - Dependencies

    private let authRepository: AuthRepositoryProtocol
    private let userRepository: UserRepositoryProtocol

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
    private(set) var photos: [Photo] = []
    private(set) var isUploadingPhotos = false
    private(set) var deletingPhotoIDs: Set<Int> = []

    private let baseURL = APIConstants.getImageBaseURL()

    var photoItems: [PhotoGalleryEditorItem] {
        photos.map { photo in
            .remote(
                id: photo.id,
                url: makePhotoURL(for: photo.imageURL),
                isMain: photo.isMain
            )
        }
    }

    var deletingPhotoItemIDs: Set<String> {
        Set(deletingPhotoIDs.map { "remote-\($0)" })
    }

    var isMutatingPhotos: Bool {
        isUploadingPhotos || !deletingPhotoIDs.isEmpty
    }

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

    func uploadPhotos(from items: [PhotosPickerItem]) async {
        let remainingSlots = max(0, Self.maxPhotosCount - photos.count)
        let limitedItems = Array(items.prefix(remainingSlots))
        guard !limitedItems.isEmpty, !isMutatingPhotos else { return }

        isUploadingPhotos = true
        clearActionError()
        defer { isUploadingPhotos = false }

        let processedPhotos = await PhotoImageProcessor.loadAndProcess(limitedItems)
        guard !Task.isCancelled else { return }

        guard !processedPhotos.isEmpty else {
            setActionError(AppError.unknown(message: "Не удалось обработать выбранные фотографии"))
            return
        }

        for processed in processedPhotos {
            guard !Task.isCancelled else { return }
            do {
                let input = PhotoInput(
                    image: processed.data,
                    orderNumber: Photo.nextOrderNumber(for: photos),
                    isMain: photos.isEmpty
                )
                let updatedPhotos = try await userRepository.uploadPhoto(input)
                applyPhotos(updatedPhotos)
            } catch {
                if AppError.isCancellation(error) {
                    return
                }
                setActionError(error)
                return
            }
        }
    }

    func deletePhoto(id: Int) async {
        guard !isUploadingPhotos, !deletingPhotoIDs.contains(id) else { return }

        deletingPhotoIDs.insert(id)
        clearActionError()
        defer { deletingPhotoIDs.remove(id) }

        do {
            let updatedPhotos = try await userRepository.deletePhoto(photoId: id)
            applyPhotos(updatedPhotos)
        } catch {
            if AppError.isCancellation(error) {
                return
            }
            setActionError(error)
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

    private func applyPhotos(_ rawPhotos: [Photo]) {
        let sorted = rawPhotos.sorted { $0.orderNumber < $1.orderNumber }
        if let mainIndex = sorted.firstIndex(where: \.isMain), mainIndex > 0 {
            var reordered = sorted
            let mainPhoto = reordered.remove(at: mainIndex)
            reordered.insert(mainPhoto, at: 0)
            photos = reordered
        } else {
            photos = sorted
        }
    }

    private func makePhotoURL(for path: String) -> URL? {
        let trimmed = path.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return baseURL.appendingPathComponent(trimmed)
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
