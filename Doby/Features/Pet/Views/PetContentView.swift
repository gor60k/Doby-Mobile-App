import SwiftUI

struct PetContentView: View {
    
    let pets: [Pet]
    let actions: PetContentActions
    let isEditing: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            if pets.isEmpty {
                VStack(alignment: .center) {
                    PrimaryEmptyView(
                        icon: "pawprint.circle.fill",
                        title: "У вас пока нет питомцев",
                        description: "Добавьте своего первого питомца, чтобы начать",
                        buttonTitle: "Добавить питомца",
                        buttonIcon: "plus",
                        action: { actions.openPetAdding() }
                    )
                }
            } else {
                ForEach(pets) { pet in
                    HStack {
                        if isEditing {
                            Button(role: .destructive) {
                                Task {
                                    actions.deletePet(pet.id)
                                }
                            } label: {
                                Image(systemName: "trash")
                            }
                            .transition(.move(edge: .leading).combined(with: .opacity))
                        }
                        
                        PetCard(
                            id: pet.id,
                            imageURL: pet.photos.first?.imageURL,
                            name: pet.name,
                            breedName: pet.breedName,
                            age: pet.age,
                            openPetProfile: { actions.openPetProfile(pet.id) }
                        )
//                        .loadingPlaceholder(isLoading: viewModel.isLoading)
                    }
                    .animation(.easeInOut, value: isEditing)
                }
            }
        }
        .padding()
    }
}
