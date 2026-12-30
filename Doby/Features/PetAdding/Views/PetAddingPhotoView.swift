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
                Label("Добавить фото", systemImage: "photo.on.rectangle.angled")
            }

            if !selectedPhotoItems.isEmpty {
                Text("Выбрано фото: \(selectedPhotoItems.count)")
                    .dsTextStyle(.footnote, color: DSColors.textSecondary)
                    .monospacedDigit()
            }
        }
    }
}
