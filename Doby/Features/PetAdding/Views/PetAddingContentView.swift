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
            
            PetAddingDetailsView(
                height: $form.height,
                weight: $form.weight,
                description: $form.description
            )
            
            PetAddingNutritionView(
                feedingType: $form.dietType,
                feedingSchedule: $form.dietPettern,
                feedingNotes: $form.dietAdditionalInfo
            )
            
            PetAddingPhotoView(
                selectedPhotoItems: $selectedPhotoItems
            )
            
            PetAddingTagsView(
                viewModel: $warningTagsViewModel,
                title: "Особые предупреждения"
            )
            
            PetAddingTagsView(
                viewModel: $featureTagsViewModel,
                title: "Особенности"
            )
        
            PetAddingSubmitView(
                addPet: {
                    addPet()
                },
                isLoading: isLoading
            )
        }
    }
}
