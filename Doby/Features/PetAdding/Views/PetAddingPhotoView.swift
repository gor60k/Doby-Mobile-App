import PhotosUI
import SwiftUI

struct PetAddingPhotoView: View {
    let photoItems: [PhotoGalleryEditorItem]
    let isEnabled: Bool
    let isProcessingPhotos: Bool
    let onAddPhotos: ([PhotosPickerItem]) async -> Void
    let onDeletePhoto: (UUID) -> Void

    var body: some View {
        PrimaryPhotoGalleryEditor(
            title: "Фотографии",
            subtitle: "Первое фото станет главным в паспорте питомца",
            items: photoItems,
            placeholderIcon: .petAbout,
            isRequired: true,
            maxCount: PetAddingViewModel.maxPhotosCount,
            isEnabled: isEnabled,
            isUploading: isProcessingPhotos,
            requiresDeleteConfirmation: false,
            onAddPhotos: onAddPhotos,
            onDeleteItem: { item in
                guard let id = item.localId else { return }
                onDeletePhoto(id)
            }
        )
    }
}
