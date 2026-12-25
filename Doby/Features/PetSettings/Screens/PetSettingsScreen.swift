import SwiftUI

struct PetSettingsScreen: View {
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
    
    var body: some View {
        content
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(viewModel.pet?.name ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Готово") {
                        Task {
                            let didSave = await viewModel.updatePet()
                            if didSave {
                                openPetProfile()
                            }
                        }
                    }
                    .disabled(viewModel.isLoading || viewModel.pet == nil)
                }

                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Готово") {
                        UIApplication.shared.sendAction(
                            #selector(UIResponder.resignFirstResponder),
                            to: nil,
                            from: nil,
                            for: nil
                        )
                    }
                }
            }
            .task {
                await viewModel.loadPet()
            }
            .errorAlert(for: viewModel)
    }
    
    @ViewBuilder
    private var content: some View {
        Form {
            PrimaryPhotoPicker(
                viewModel: viewModel.photoPickerViewModel,
                currentPhotoURL: viewModel.currentPhotoURL,
                onImageReady: { data in
                    await viewModel.uploadPhoto(data)
                },
                
                placeholderIcon: "pawprint.fill",
                title: "Профиль питомца",
                subtitle: "Управляйте данными вашего питомца"
            )
            
            PetSettingsDetailsView(
                height: $viewModel.form.height,
                weight: $viewModel.form.weight,
                description: $viewModel.form.description
            )
            
            PetSettingsDietView(
                dietType: $viewModel.form.dietType,
                dietPattern: $viewModel.form.dietPatterns,
                dietAdditionalInfo: $viewModel.form.dietAdditionalInfo
            )
            
            PetSettingsTagsView(
                viewModel: $viewModel.warningTagsViewModel,
                title: "Особые предупреждения"
            )
            
            PetSettingsTagsView(
                viewModel: $viewModel.featureTagsViewModel,
                title: "Особенности"
            )
        }
    }
}
