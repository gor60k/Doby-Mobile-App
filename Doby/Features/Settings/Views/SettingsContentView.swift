import SwiftUI
import PhotosUI

struct SettingsContentView: View {

    @Binding var form: SettingsFormData
    let cities: [City]
    let photoURL: URL?
    let photoPickerViewModel: PrimaryPhotoPickerViewModel
    let actions: SettingsContentActions

    var body: some View {
        Form {
            PrimaryPhotoPicker(
                viewModel: photoPickerViewModel,
                currentPhotoURL: photoURL,
                onImageReady: { data in
                    await actions.uploadPhoto(data)
                },
                placeholderIcon: "person.fill",
                title: "Фото профиля",
                subtitle: "Отображается в вашем профиле и чатах"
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
    @Previewable @State var photoPickerViewModel = PrimaryPhotoPickerViewModel()

    NavigationStack {
        SettingsContentView(
            form: $form,
            cities: PreviewFixtures.cities,
            photoURL: nil,
            photoPickerViewModel: photoPickerViewModel,
            actions: SettingsContentActions(
                uploadPhoto: { _ in },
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
    @Previewable @State var photoPickerViewModel = PrimaryPhotoPickerViewModel()

    NavigationStack {
        SettingsContentView(
            form: $form,
            cities: PreviewFixtures.cities,
            photoURL: nil,
            photoPickerViewModel: photoPickerViewModel,
            actions: SettingsContentActions(
                uploadPhoto: { _ in },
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
