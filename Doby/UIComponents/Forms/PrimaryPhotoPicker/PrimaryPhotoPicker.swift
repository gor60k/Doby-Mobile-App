import SwiftUI
import Kingfisher
import PhotosUI

struct PrimaryPhotoPicker: View {
    @Environment(\.dsPalette) private var palette
    @State private var selectedPhotoItem: PhotosPickerItem?

    let viewModel: PrimaryPhotoPickerViewModel
    let currentPhotoURL: URL?
    let onImageReady: (Data) async -> Void

    let placeholderIcon: String
    let title: String
    let subtitle: String

    private var hasPhoto: Bool {
        viewModel.selectedPhotoImage != nil || currentPhotoURL != nil
    }

    var body: some View {
        Section {
            VStack(spacing: DSSpacing.md) {
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    VStack(spacing: DSSpacing.xs) {
                        ZStack(alignment: .bottomTrailing) {
                            PrimaryPhotoPickerAvatar(
                                selectedPhotoImage: viewModel.selectedPhotoImage,
                                currentPhotoURL: currentPhotoURL,
                                placeholderIcon: placeholderIcon
                            )

                            PrimaryPhotoPickerCameraBadge()
                        }

                        Text(hasPhoto ? "Изменить фото" : "Загрузить фото")
                            .dsTextStyle(.subheadline, color: palette.ink)
                    }
                }
                .buttonStyle(.plain)
                .task(id: selectedPhotoItem) {
                    guard let selectedPhotoItem else { return }

                    guard let data = await viewModel.processPhoto(selectedPhotoItem) else {
                        return
                    }

                    await onImageReady(data)
                }

                VStack(spacing: DSSpacing.xxs) {
                    Text(title)
                        .dsTextStyle(.headline, color: DSColors.textPrimary)
                    Text(subtitle)
                        .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity)
            .listRowInsets(
                EdgeInsets(
                    top: DSSpacing.md,
                    leading: DSSpacing.md,
                    bottom: DSSpacing.md,
                    trailing: DSSpacing.md
                )
            )
            .listRowBackground(DSColors.bgSurface)
        }
    }
}
