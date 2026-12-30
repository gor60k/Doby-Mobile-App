import SwiftUI
import PhotosUI

struct PetAddingPhotoView: View {
    @Binding var selectedPhotoItems: [PhotosPickerItem]

    var body: some View {
        Section(
            header: PrimaryFormSectionHeader(title: "Фотографии", isRequired: true)
        ) {
            PhotosPicker(
                selection: $selectedPhotoItems,
                maxSelectionCount: 10,
                matching: .images
            ) {
                Label {
                    Text("Добавить фото")
                } icon: {
                    DSIconView(.chatPhoto, size: 23)
                }
                .foregroundStyle(DSColors.textPrimary)
            }

            if !selectedPhotoItems.isEmpty {
                Text("Выбрано фото: \(selectedPhotoItems.count)")
                    .dsTextStyle(.footnote, color: DSColors.textSecondary)
                    .monospacedDigit()
            }
        }
    }
}
