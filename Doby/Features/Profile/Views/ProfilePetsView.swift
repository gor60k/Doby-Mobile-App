import SwiftUI

struct ProfilePetsView: View {
    @Environment(PrimaryColorService.self) private var primaryColorService
    @Environment(\.userTarget) private var target
    
    @Binding var currentPage: Int
    
    let pets: [Pet]
    
    // MARK: - Функции для перехода на дочерние экраны
    let openPetAdding: () -> Void
    let openPetProfile: (Int) -> Void
    
    private var emptyViewTitle: String {
        if target.isCurrentUser {
            return "Вы пока не добавили ни одного питомца"
        } else {
            return "Пользователь пока не добавил ни одного питомца"
        }
    }
    
    var body: some View {
        if pets.isEmpty {
            PrimaryEmptyView(
                icon: "pawprint.circle.fill",
                title: emptyViewTitle,
                description: "Добавьте своего первого питомца, чтобы начать",
                buttonTitle: "Добавить питомца",
                buttonIcon: "plus",
                action: { openPetAdding() }
            )
        } else {
            ZStack(alignment: .topTrailing) {
                VStack {
                    VStack {
                        PrimarySlider(
                            currentPage: $currentPage,
                            items: pets
                        ) { pet in
                            ProfilePetCardView(
                                id: pet.id,
                                imageURL: pet.photos.first(where: \.isMain)?.imageURL ?? pet.photos.first?.imageURL,
                                name: pet.name,
                                breedName: pet.breedName,
                                age: pet.age,
                                gender: pet.gender,
                                description: pet.additionalInfo,
                                openPetProfile: { id in
                                    openPetProfile(id)
                                }
                            )
                        }
                        .frame(height: 200)
                        
                        PrimaryPagination(
                            numberOfPages: pets.count,
                            currentPage: min(currentPage, max(pets.count - 1, 0))
                        )
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if target.isCurrentUser {
                        UtilityButton(
                            action: { openPetAdding() },
                            icon: "plus"
                        )
                        .padding(.vertical, 16)
                        .padding(.trailing, 16)
                    }
                }
            }
            .onChange(of: pets.count) { _, newCount in
                if newCount > 0 && currentPage >= newCount {
                    currentPage = newCount - 1
                } else if newCount == 0 {
                    currentPage = 0
                }
            }
        }
    }
}
