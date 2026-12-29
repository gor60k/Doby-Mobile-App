import SwiftUI

struct PetProfileContentView: View {

    let pet: Pet
    let infoItems: [PetProfileInfoItem]
    let openSettings: () -> Void
    let onPhotoTap: (Int) -> Void

    init(
        pet: Pet,
        infoItems: [PetProfileInfoItem],
        openSettings: @escaping () -> Void,
        onPhotoTap: @escaping (Int) -> Void = { _ in }
    ) {
        self.pet = pet
        self.infoItems = infoItems
        self.openSettings = openSettings
        self.onPhotoTap = onPhotoTap
    }

    @State private var currentPage = 0
    @State private var selection: PetDetailsTab = .about

    var body: some View {
        VStack(spacing: 0) {
            PetProfileGallaryView(
                currentPage: $currentPage,
                items: pet.photos,
                onOpenGallery: onPhotoTap
            )

            PetProfileLabelView(
                name: pet.name,
                species: pet.breedName,
                age: pet.age,
                gender: pet.gender
            )

            VStack(spacing: DSSpacing.lg) {
                PrimaryCollapsibleSection(title: "О питомце", icon: "pawprint") {
                    VStack(spacing: DSSpacing.md) {
                        HStack(spacing: DSSpacing.xs) {
                            ForEach(Array(infoItems.enumerated()), id: \.offset) { _, item in
                                PetProfileInfoCardView(item: item)
                            }

                            DSStatTile(
                                label: "Возраст",
                                value: pet.age.yearsString,
                                variant: .warmTint
                            )
                        }

                        PetProfileDetailsView(
                            selection: $selection,
                            aboutValue: .about,
                            feedbackValue: .feedback,
                            options: PetDetailsTab.allCases,
                            title: \.title,
                            description: pet.additionalInfo,
                            buttonAction: openSettings
                        )
                    }
                }

                PrimaryCollapsibleSection(title: "Особенности", icon: "tag") {
                    PetProfileTagsView(tags: pet.specificTags)
                }

                PrimaryCollapsibleSection(title: "Питание", icon: "fork.knife") {
                    PetProfileDietView(
                        dietType: pet.dietType,
                        dietPatterns: pet.dietPatterns,
                        dietAdditionalInfo: pet.dietAdditionalInfo
                    )
                }

                PrimaryCollapsibleSection(title: "Важные предупреждения", icon: "exclamationmark.triangle") {
                    PetProfileTagsView(
                        tags: pet.warningTags,
                        style: .danger
                    )
                }
            }
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .padding(.top, -DSSpacing.md)
            .padding(.bottom, DSSpacing.xxl)
        }
    }
}

#Preview("Собака") {
    let pet = PreviewFixtures.petVarya

    ScrollView {
        PetProfileContentView(
            pet: pet,
            infoItems: [.weight(pet.weight), .height(pet.height)],
            openSettings: {}
        )
    }
    .ignoresSafeArea(edges: .top)
    .dsSurfaceBackground()
    .PreviewAppEnvironment()
}

#Preview("Кошка (Тёмная)") {
    let pet = PreviewFixtures.petMila

    ScrollView {
        PetProfileContentView(
            pet: pet,
            infoItems: [.weight(pet.weight), .height(pet.height)],
            openSettings: {}
        )
    }
    .ignoresSafeArea(edges: .top)
    .dsSurfaceBackground()
    .PreviewAppEnvironment(theme: .dark)
}
