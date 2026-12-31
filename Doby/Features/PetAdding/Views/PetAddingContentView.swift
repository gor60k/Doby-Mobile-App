import SwiftUI
import PhotosUI

struct PetAddingContentView: View {

    @Binding var form: PetAddingFormData
    let photoItems: [PhotoGalleryEditorItem]
    let isProcessingPhotos: Bool
    @Binding var warningTagsViewModel: PrimaryTagsViewModel
    @Binding var featureTagsViewModel: PrimaryTagsViewModel

    let onAddPhotos: ([PhotosPickerItem]) async -> Void
    let onDeletePhoto: (UUID) -> Void
    let addPet: () -> Void
    let isLoading: Bool

    var body: some View {
        Form {
            PetAddingInfoView(
                petType: $form.petType,
                petGender: $form.petGender,
                name: $form.name,
                breedName: $form.breedName,
                age: $form.age
            )
            .listRowBackground(DSColors.bgSurface)

            PetAddingDetailsView(
                height: $form.height,
                weight: $form.weight,
                description: $form.description
            )
            .listRowBackground(DSColors.bgSurface)

            PetAddingNutritionView(
                feedingType: $form.dietType,
                feedingSchedule: $form.dietPattern,
                feedingNotes: $form.dietAdditionalInfo
            )
            .listRowBackground(DSColors.bgSurface)

            PetAddingPhotoView(
                photoItems: photoItems,
                isEnabled: !isLoading,
                isProcessingPhotos: isProcessingPhotos,
                onAddPhotos: onAddPhotos,
                onDeletePhoto: onDeletePhoto
            )

            PetAddingTagsView(
                viewModel: $warningTagsViewModel,
                title: "Важные предупреждения"
            )
            .listRowBackground(DSColors.bgSurface)

            PetAddingTagsView(
                viewModel: $featureTagsViewModel,
                title: "Особенности"
            )
            .listRowBackground(DSColors.bgSurface)

            PetAddingSubmitView(
                addPet: {
                    addPet()
                },
                isLoading: isLoading
            )
        }
    }
}

#Preview("Пустая форма") {
    @Previewable @State var form = PetAddingFormData()
    @Previewable @State var warningTags = PrimaryTagsViewModel(
        type: .warning,
        placeholder: "Например: аллергия"
    )
    @Previewable @State var featureTags = PrimaryTagsViewModel(
        type: .feature,
        placeholder: "Например: любит детей"
    )

    NavigationStack {
        PetAddingContentView(
            form: $form,
            photoItems: [],
            isProcessingPhotos: false,
            warningTagsViewModel: $warningTags,
            featureTagsViewModel: $featureTags,
            onAddPhotos: { _ in },
            onDeletePhoto: { _ in },
            addPet: {},
            isLoading: false
        )
        .scrollContentBackground(.hidden)
        .dsCanvasBackground()
    }
    .PreviewAppEnvironment()
}

#Preview("Заполненная") {
    @Previewable @State var form = PetAddingFormData(pet: PreviewFixtures.petVarya)
    @Previewable @State var warningTags = PrimaryTagsViewModel(
        type: .warning,
        placeholder: "Например: аллергия",
        tags: PreviewFixtures.petVarya.warningTags
    )
    @Previewable @State var featureTags = PrimaryTagsViewModel(
        type: .feature,
        placeholder: "Например: любит детей",
        tags: PreviewFixtures.petVarya.specificTags
    )

    NavigationStack {
        PetAddingContentView(
            form: $form,
            photoItems: [],
            isProcessingPhotos: false,
            warningTagsViewModel: $warningTags,
            featureTagsViewModel: $featureTags,
            onAddPhotos: { _ in },
            onDeletePhoto: { _ in },
            addPet: {},
            isLoading: false
        )
        .scrollContentBackground(.hidden)
        .dsCanvasBackground()
    }
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    @Previewable @State var form = PetAddingFormData(pet: PreviewFixtures.petVarya)
    @Previewable @State var warningTags = PrimaryTagsViewModel(
        type: .warning,
        placeholder: "Например: аллергия",
        tags: PreviewFixtures.petVarya.warningTags
    )
    @Previewable @State var featureTags = PrimaryTagsViewModel(
        type: .feature,
        placeholder: "Например: любит детей",
        tags: PreviewFixtures.petVarya.specificTags
    )

    NavigationStack {
        PetAddingContentView(
            form: $form,
            photoItems: [],
            isProcessingPhotos: false,
            warningTagsViewModel: $warningTags,
            featureTagsViewModel: $featureTags,
            onAddPhotos: { _ in },
            onDeletePhoto: { _ in },
            addPet: {},
            isLoading: false
        )
        .scrollContentBackground(.hidden)
        .dsCanvasBackground()
    }
    .PreviewAppEnvironment(theme: .dark)
}
