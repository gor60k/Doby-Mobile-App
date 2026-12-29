import SwiftUI

struct ProfilePetsView: View {
    @Environment(\.userTarget) private var target
    @Environment(\.dsPalette) private var palette

    let pets: [Pet]

    let openPetAdding: () -> Void
    let openPetProfile: (Int) -> Void

    private var emptyTitle: String {
        target.isCurrentUser ? "Питомцев пока нет" : "Питомцы не добавлены"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            DSSectionHeader(
                title: "Питомцы",
                icon: "pawprint",
                actionTitle: target.isCurrentUser && !pets.isEmpty ? "Добавить" : nil,
                action: openPetAdding
            )
            .padding(.horizontal, DSSpacing.screenHorizontal)

            if pets.isEmpty {
                emptyPetsCard
                    .padding(.horizontal, DSSpacing.screenHorizontal)
            } else if pets.count == 1, let pet = pets.first {
                petCard(for: pet, style: .wide)
                    .padding(.horizontal, DSSpacing.screenHorizontal)
            } else {
                ScrollView(.horizontal) {
                    LazyHStack(spacing: DSSpacing.sm) {
                        ForEach(pets) { pet in
                            petCard(for: pet, style: .carousel)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollIndicators(.hidden)
                .scrollTargetBehavior(.viewAligned)
                .contentMargins(.horizontal, DSSpacing.screenHorizontal, for: .scrollContent)
                .scrollClipDisabled()
            }
        }
    }

    private func petCard(for pet: Pet, style: ProfilePetCardView.Style) -> some View {
        ProfilePetCardView(
            id: pet.id,
            imageURL: pet.photos.first(where: \.isMain)?.imageURL ?? pet.photos.first?.imageURL,
            name: pet.name,
            breedName: pet.breedName,
            age: pet.age,
            gender: pet.gender,
            weight: pet.weight,
            height: pet.height,
            description: pet.additionalInfo,
            style: style,
            openPetProfile: openPetProfile
        )
    }

    private var emptyPetsCard: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            HStack(spacing: DSSpacing.sm) {
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(palette.ink)
                    .frame(width: 44, height: 44)
                    .background(
                        RoundedRectangle.ds(DSRadius.sm)
                            .fill(palette.soft)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(emptyTitle)
                        .dsTextStyle(.headline, color: DSColors.textPrimary)

                    if target.isCurrentUser {
                        Text("Добавьте питомца, чтобы создать его паспорт")
                            .dsTextStyle(.footnote, color: DSColors.textSecondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            if target.isCurrentUser {
                PrimaryButton(
                    title: "Добавить питомца",
                    icon: "plus",
                    action: openPetAdding,
                    size: .medium
                )
            }
        }
        .padding(DSSpacing.md)
        .dsCardSurface(radius: DSRadius.lg, hasShadow: false)
    }
}

#Preview("Несколько питомцев") {
    ProfilePetsView(
        pets: PreviewFixtures.pets,
        openPetAdding: {},
        openPetProfile: { _ in }
    )
    .padding(.vertical)
    .dsSurfaceBackground()
    .environment(\.userTarget, .currentUser)
    .PreviewAppEnvironment()
}

#Preview("Один питомец") {
    ProfilePetsView(
        pets: [PreviewFixtures.petVarya],
        openPetAdding: {},
        openPetProfile: { _ in }
    )
    .padding(.vertical)
    .dsSurfaceBackground()
    .environment(\.userTarget, .currentUser)
    .PreviewAppEnvironment()
}

#Preview("Нет питомцев") {
    ProfilePetsView(
        pets: [],
        openPetAdding: {},
        openPetProfile: { _ in }
    )
    .padding(.vertical)
    .dsSurfaceBackground()
    .environment(\.userTarget, .currentUser)
    .PreviewAppEnvironment()
}
