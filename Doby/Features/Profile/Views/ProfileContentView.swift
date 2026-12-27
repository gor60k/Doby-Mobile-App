import SwiftUI

struct ProfileContentView: View {
    let user: User
    let pets: [Pet]
    let orders: [Order]
    let target: ProfileTarget
    let profileNavigation: ProfileNavigation
    let onPhotoTap: () -> Void

    @Binding var currentPage: Int

    @State private var selection: ProfileDetailsTab = .about

    private var isOwner: Bool { target == .currentUser }

    var body: some View {
        VStack(spacing: DSSpacing.lg) {
            ProfileHeaderView(
                uuid: user.uuid,
                photo: user.photos?.first(where: \.isMain) ?? user.photos?.first,
                username: user.username,
                firstName: user.firstName,
                lastName: user.lastName,
                cityName: user.city?.name,
                petsCount: pets.count,
                showPhotoGallery: onPhotoTap
            )

            PrimaryCollapsibleSection(title: "Питомцы", icon: "pawprint") {
                ProfilePetsView(
                    currentPage: $currentPage,
                    pets: pets,
                    openPetAdding: profileNavigation.openPetAdding,
                    openPetProfile: profileNavigation.openPetProfile
                )
            }

            PrimaryCollapsibleSection(title: "Подробнее", icon: "person.text.rectangle") {
                ProfileDetailsView(
                    selection: $selection,
                    aboutValue: .about,
                    feedbackValue: .feedback,
                    options: ProfileDetailsTab.allCases,
                    title: { $0.rawValue },
                    bio: user.bio ?? "",
                    buttonAction: profileNavigation.openSettings
                )
            }

            if isOwner {
                PrimaryCollapsibleSection(title: "История заказов", icon: "clock.arrow.circlepath") {
                    VStack(spacing: DSSpacing.sm) {
                        ForEach(orders, id: \.self) { order in
                            PrimaryOrderCard(order: order)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, DSSpacing.screenHorizontal)
        .padding(.vertical, DSSpacing.md)
    }
}
