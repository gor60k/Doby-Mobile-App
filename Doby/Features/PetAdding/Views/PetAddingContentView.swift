import SwiftUI
import PhotosUI

struct PetAddingContentView: View {
    
    @Binding var form: PetAddingFormData
    @Binding var selectedPhotoItems: [PhotosPickerItem]
    @Binding var warningTagsViewModel: PrimaryTagsViewModel
    @Binding var featureTagsViewModel: PrimaryTagsViewModel
    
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
                selectedPhotoItems: $selectedPhotoItems
            )
            .listRowBackground(DSColors.bgSurface)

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
