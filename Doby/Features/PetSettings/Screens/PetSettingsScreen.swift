import SwiftUI

struct PetSettingsScreen: View {
    @Environment(\.dsPalette) private var palette

    @State private var viewModel: PetSettingsViewModel

    let petId: Int
    let ownerUUID: String

    let openPetProfile: () -> Void

    init(
        viewModel: PetSettingsViewModel,
        petId: Int,
        ownerUUID: String,
        openPetProfile: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: viewModel)

        self.petId = petId
        self.ownerUUID = ownerUUID
        self.openPetProfile = openPetProfile
    }

    private func savePet() {
        Task {
            let didSave = await viewModel.updatePet()
            if didSave {
                openPetProfile()
            }
        }
    }

    var body: some View {
        content
            .scrollContentBackground(.hidden)
            .dsCanvasBackground()
            .tint(palette.ink)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(viewModel.pet?.name ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarVisibility(.hidden, for: .tabBar)
            .safeAreaBar(edge: .bottom) {
                PrimaryButton(
                    title: viewModel.isLoading ? "Сохраняем…" : "Сохранить",
                    isEnabled: !viewModel.isLoading && !viewModel.isMutatingPhotos && viewModel.pet != nil,
                    action: savePet
                )
                .padding(.horizontal, DSSpacing.screenHorizontal)
                .padding(.vertical, DSSpacing.xs)
            }
            .task {
                await viewModel.loadPet()
            }
            .errorAlert(for: viewModel)
    }

    @ViewBuilder
    private var content: some View {
        Form {
            PrimaryPhotoGalleryEditor(
                title: "Фото питомца",
                subtitle: "Отображается в паспорте и заказах",
                items: viewModel.photoItems,
                placeholderIcon: .petAbout,
                maxCount: PetSettingsViewModel.maxPhotosCount,
                isEnabled: viewModel.pet != nil,
                isUploading: viewModel.isUploadingPhotos,
                deletingItemIDs: viewModel.deletingPhotoItemIDs,
                requiresDeleteConfirmation: true,
                onAddPhotos: { items in
                    await viewModel.uploadPhotos(from: items)
                },
                onDeleteItem: { item in
                    guard let photoId = item.remoteId else { return }
                    await viewModel.deletePhoto(id: photoId)
                }
            )

            PetSettingsDetailsView(
                height: $viewModel.form.height,
                weight: $viewModel.form.weight,
                description: $viewModel.form.description
            )
            .listRowBackground(DSColors.bgSurface)

            PetSettingsDietView(
                dietType: $viewModel.form.dietType,
                dietPattern: $viewModel.form.dietPatterns,
                dietAdditionalInfo: $viewModel.form.dietAdditionalInfo
            )
            .listRowBackground(DSColors.bgSurface)

            PetSettingsTagsView(
                viewModel: $viewModel.warningTagsViewModel,
                title: "Важные предупреждения"
            )
            .listRowBackground(DSColors.bgSurface)

            PetSettingsTagsView(
                viewModel: $viewModel.featureTagsViewModel,
                title: "Особенности"
            )
            .listRowBackground(DSColors.bgSurface)
        }
    }
}

#Preview("Редактирование") {
    NavigationStack {
        PetSettingsScreen(
            viewModel: .preview(),
            petId: PreviewFixtures.petVarya.id,
            ownerUUID: PreviewFixtures.currentUserUUID,
            openPetProfile: {}
        )
    }
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    NavigationStack {
        PetSettingsScreen(
            viewModel: .preview(),
            petId: PreviewFixtures.petVarya.id,
            ownerUUID: PreviewFixtures.currentUserUUID,
            openPetProfile: {}
        )
    }
    .PreviewAppEnvironment(theme: .dark)
}
