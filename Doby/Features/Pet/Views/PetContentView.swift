import SwiftUI

struct PetContentView: View {

    let pets: [Pet]
    let actions: PetContentActions
    let isEditing: Bool

    var body: some View {
        if pets.isEmpty {
            PrimaryEmptyView(
                icon: "pawprint",
                title: "У вас пока нет питомцев",
                description: "Добавьте питомца, чтобы создать его паспорт",
                buttonTitle: "Добавить питомца",
                buttonIcon: "plus",
                action: { actions.openPetAdding() }
            )
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .containerRelativeFrame(.vertical)
        } else {
            VStack(spacing: DSSpacing.sm) {
                ForEach(pets) { pet in
                    HStack(spacing: DSSpacing.sm) {
                        if isEditing {
                            Button(role: .destructive) {
                                actions.deletePet(pet.id)
                            } label: {
                                Image(systemName: "trash.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(DSColors.danger)
                                    .frame(width: DSSpacing.minTouchTarget, height: DSSpacing.minTouchTarget)
                                    .background(
                                        Circle()
                                            .fill(DSColors.dangerSoft)
                                    )
                            }
                            .buttonStyle(.plain)
                            .transition(.move(edge: .leading).combined(with: .opacity))
                        }

                        PetCard(
                            id: pet.id,
                            imageURL: pet.photos.first(where: \.isMain)?.imageURL ?? pet.photos.first?.imageURL,
                            name: pet.name,
                            breedName: pet.breedName,
                            age: pet.age,
                            openPetProfile: { actions.openPetProfile(pet.id) }
                        )
                    }
                }
            }
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .padding(.vertical, DSSpacing.md)
        }
    }
}

#Preview("Питомцы") {
    ScrollView {
        PetContentView(
            pets: PreviewFixtures.pets,
            actions: PetContentActions(
                openPetAdding: {},
                deletePet: { _ in },
                openPetProfile: { _ in }
            ),
            isEditing: false
        )
    }
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}

#Preview("Редактирование") {
    ScrollView {
        PetContentView(
            pets: PreviewFixtures.pets,
            actions: PetContentActions(
                openPetAdding: {},
                deletePet: { _ in },
                openPetProfile: { _ in }
            ),
            isEditing: true
        )
    }
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}

#Preview("Пустой список") {
    ScrollView {
        PetContentView(
            pets: [],
            actions: PetContentActions(
                openPetAdding: {},
                deletePet: { _ in },
                openPetProfile: { _ in }
            ),
            isEditing: false
        )
    }
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    ScrollView {
        PetContentView(
            pets: PreviewFixtures.pets,
            actions: PetContentActions(
                openPetAdding: {},
                deletePet: { _ in },
                openPetProfile: { _ in }
            ),
            isEditing: false
        )
    }
    .dsCanvasBackground()
    .PreviewAppEnvironment(theme: .dark)
}
