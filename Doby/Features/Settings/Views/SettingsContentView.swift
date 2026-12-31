import SwiftUI
import PhotosUI

struct SettingsContentView: View {

    @Binding var form: SettingsFormData
    let cities: [City]
    let photoItems: [PhotoGalleryEditorItem]
    let isUploadingPhotos: Bool
    let deletingPhotoItemIDs: Set<String>
    let actions: SettingsContentActions

    var body: some View {
        Form {
            PrimaryPhotoGalleryEditor(
                title: "Фото профиля",
                subtitle: "Отображается в вашем профиле и чатах",
                items: photoItems,
                placeholderIcon: .tabProfile,
                maxCount: SettingsViewModel.maxPhotosCount,
                isUploading: isUploadingPhotos,
                deletingItemIDs: deletingPhotoItemIDs,
                requiresDeleteConfirmation: true,
                onAddPhotos: { items in
                    await actions.uploadPhotos(items)
                },
                onDeleteItem: { item in
                    guard let photoId = item.remoteId else { return }
                    await actions.deletePhoto(photoId)
                }
            )

            SettingsPersonalInfoView(
                name: $form.firstName,
                surname: $form.lastName,
                phone: $form.phone,
                selectedCityId: $form.selectedCityId,
                cities: cities
            )
            .listRowBackground(DSColors.bgSurface)

            SettingsBIOView(bio: $form.bio)
                .listRowBackground(DSColors.bgSurface)

            SettingsAccountInfoView(
                email: $form.email
            )
            .listRowBackground(DSColors.bgSurface)

            SettingsAppView(
                appearanceAction: { actions.openAppearance() },
                privacyAction: { actions.openPrivacy() },
                notificationsAction: { actions.openNotifications() }
            )
            .listRowBackground(DSColors.bgSurface)

            Section(
                header: PrimaryFormSectionHeader(title: "Аккаунт")
            ) {
                Button("Выйти", role: .destructive) {
                    actions.logout()
                }
                .foregroundStyle(DSColors.danger)
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .listRowBackground(DSColors.bgSurface)
        }
        .scrollContentBackground(.hidden)
    }
}

#Preview("Настройки") {
    @Previewable @State var form = SettingsFormData(user: PreviewFixtures.currentUser)

    NavigationStack {
        SettingsContentView(
            form: $form,
            cities: PreviewFixtures.cities,
            photoItems: [
                .remote(id: 1, url: nil, isMain: true),
                .remote(id: 2, url: nil, isMain: false)
            ],
            isUploadingPhotos: false,
            deletingPhotoItemIDs: [],
            actions: SettingsContentActions(
                uploadPhotos: { _ in },
                deletePhoto: { _ in },
                openAppearance: {},
                openPrivacy: {},
                openNotifications: {},
                logout: {}
            )
        )
        .dsCanvasBackground()
    }
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    @Previewable @State var form = SettingsFormData(user: PreviewFixtures.currentUser)

    NavigationStack {
        SettingsContentView(
            form: $form,
            cities: PreviewFixtures.cities,
            photoItems: [],
            isUploadingPhotos: false,
            deletingPhotoItemIDs: [],
            actions: SettingsContentActions(
                uploadPhotos: { _ in },
                deletePhoto: { _ in },
                openAppearance: {},
                openPrivacy: {},
                openNotifications: {},
                logout: {}
            )
        )
        .dsCanvasBackground()
    }
    .PreviewAppEnvironment(theme: .dark)
}
