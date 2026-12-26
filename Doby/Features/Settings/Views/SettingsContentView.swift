import SwiftUI
import PhotosUI

struct SettingsContentView: View {
    
    @Binding var form: SettingsFormData
    let cities: [City]
    let photoURL: URL?
    let photoPickerViewModel: PrimaryPhotoPickerViewModel
    let actions: SettingsContentActions

    @State private var isLogoutConfirmationPresented = false
    
    var body: some View {
        Form {
            PrimaryPhotoPicker(
                viewModel: photoPickerViewModel,
                currentPhotoURL: photoURL,
                onImageReady: { data in
                    await actions.uploadPhoto(data)
                },
                
                placeholderIcon: "person.fill",
                title: "Ваш профиль",
                subtitle: "Управляйте своими данными и настройками приложения"
            )
            
            SettingsPersonalInfoView(
                name: $form.firstName,
                surname: $form.lastName,
                phone: $form.phone,
                selectedCityId: $form.selectedCityId,
                cities: cities
            )
            
            SettingsBIOView(bio: $form.bio)
            
            SettingsAccountInfoView(
                email: $form.email
            )
            
            SettingsAppView(
                appearanceAction: { actions.openAppearance() },
                privacyAction: { actions.openPrivacy() },
                notificationsAction: { actions.openNotifications() }
            )
            
            Section("Аккаунт") {
                Button("Выйти", role: .destructive) {
                    isLogoutConfirmationPresented = true
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .confirmationDialog(
            "Выйти из аккаунта?",
            isPresented: $isLogoutConfirmationPresented,
            titleVisibility: .visible
        ) {
            Button("Выйти", role: .destructive) {
                actions.logout()
            }
            Button("Отмена", role: .cancel) {}
        }
    }
}
