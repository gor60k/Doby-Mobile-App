import SwiftUI

struct PetProfileContentView: View {
    
    let pet: Pet
    let infoItems: [PetProfileInfoItem]
    let openSettings: () -> Void

    // Локальное UI-состояние
    @State private var currentPage = 0
    @State private var selection: PetDetailsTab = .about
    
    var body: some View {
        VStack(spacing: 0) {
            PetProfileGallaryView(
                currentPage: $currentPage,
                items: pet.photos
            )
            
            PetProfileLabelView(
                name: pet.name,
                species: pet.breedName,
                age: pet.age,
                gender: pet.gender
            )
            
            section {
                PrimaryCollapsibleSection(title: "Подробнее") {
                    VStack(spacing: 10) {
                        HStack(spacing: 8) {
                            ForEach(Array(infoItems.enumerated()), id: \.offset) { _, item in
                                PetProfileInfoCardView(item: item)
                            }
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
            }
            
            section {
                PrimaryCollapsibleSection(title: "Мои особенности") {
                    PetProfileTagsView(tags: pet.specificTags)
                }
            }
            
            section {
                PrimaryCollapsibleSection(title: "Что я ем") {
                    PetProfileDietView(
                        dietType: pet.dietType,
                        dietPatterns: pet.dietPatterns,
                        dietAdditionalInfo: pet.dietAdditionalInfo
                    )
                }
            }
            
            section {
                PrimaryCollapsibleSection(title: "Важные предупреждения!") {
                    PetProfileTagsView(tags: pet.warningTags)
                }
            }
        }
    }
}
