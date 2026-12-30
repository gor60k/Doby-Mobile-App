import SwiftUI

struct PetProfileContentView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let pet: Pet
    let infoItems: [PetProfileInfoItem]
    let isStale: Bool
    let staleError: Error?
    let isRefreshing: Bool
    let heroTransitionNamespace: Namespace.ID?
    let openSettings: () -> Void
    let onPhotoTap: (Int) -> Void
    let onRefresh: (@MainActor @Sendable () async -> Void)?

    init(
        pet: Pet,
        infoItems: [PetProfileInfoItem],
        isStale: Bool = false,
        staleError: Error? = nil,
        isRefreshing: Bool = false,
        heroTransitionNamespace: Namespace.ID? = nil,
        openSettings: @escaping () -> Void,
        onPhotoTap: @escaping (Int) -> Void = { _ in },
        onRefresh: (@MainActor @Sendable () async -> Void)? = nil
    ) {
        self.pet = pet
        self.infoItems = infoItems
        self.isStale = isStale
        self.staleError = staleError
        self.isRefreshing = isRefreshing
        self.heroTransitionNamespace = heroTransitionNamespace
        self.openSettings = openSettings
        self.onPhotoTap = onPhotoTap
        self.onRefresh = onRefresh
    }

    @State private var currentPage = 0
    @State private var selection: PetDetailsTab = .about

    var body: some View {
        ProfileParallaxScrollView(
            heroHeight: 380,
            onRefresh: onRefresh
        ) {
            PetProfileGallaryView(
                currentPage: $currentPage,
                items: pet.photos,
                onOpenGallery: onPhotoTap
            )
            .optionalMatchedTransitionSource(id: "heroGallery", in: heroTransitionNamespace)
        } headerCard: { isCompact in
            PetProfileLabelView(
                name: pet.name,
                species: pet.breedName,
                age: pet.age,
                gender: pet.gender,
                isCompact: isCompact
            )
        } content: {
            VStack(spacing: DSSpacing.lg) {
                if isStale {
                    DSStaleBanner(
                        error: staleError,
                        isRefreshing: isRefreshing,
                        onRetry: onRefresh.map { refresh in
                            {
                                Task {
                                    await refresh()
                                }
                            }
                        }
                    )
                }

                PrimaryCollapsibleSection(title: "О питомце", icon: .petAbout) {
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

                PrimaryCollapsibleSection(title: "Особенности", icon: .petTraits) {
                    PetProfileTagsView(tags: pet.specificTags)
                }

                PrimaryCollapsibleSection(title: "Питание", icon: .petNutrition) {
                    PetProfileDietView(
                        dietType: pet.dietType,
                        dietPatterns: pet.dietPatterns,
                        dietAdditionalInfo: pet.dietAdditionalInfo
                    )
                }

                PrimaryCollapsibleSection(title: "Важные предупреждения", icon: .petCareNote) {
                    PetProfileTagsView(
                        tags: pet.warningTags,
                        style: .danger
                    )
                }
            }
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .animation(
                DSMotion.resolved(DSMotion.standard, reduceMotion: reduceMotion),
                value: isStale
            )
        }
    }
}

#Preview("Собака") {
    let pet = PreviewFixtures.petVarya

    NavigationStack {
        PetProfileContentView(
            pet: pet,
            infoItems: [.weight(pet.weight), .height(pet.height)],
            openSettings: {}
        )
    }
    .dsSurfaceBackground()
    .PreviewAppEnvironment()
}

#Preview("Кошка (Тёмная)") {
    let pet = PreviewFixtures.petMila

    NavigationStack {
        PetProfileContentView(
            pet: pet,
            infoItems: [.weight(pet.weight), .height(pet.height)],
            openSettings: {}
        )
    }
    .dsSurfaceBackground()
    .PreviewAppEnvironment(theme: .dark)
}
