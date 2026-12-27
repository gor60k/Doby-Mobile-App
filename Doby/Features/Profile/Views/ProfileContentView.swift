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
        VStack(spacing: DSSpacing.xs) {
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

#Preview("Мой профиль") {
    @Previewable @State var currentPage = 0

    ScrollView {
        ProfileContentView(
            user: PreviewFixtures.currentUser,
            pets: PreviewFixtures.pets,
            orders: ProfileOrdersViewModel.mock.orders,
            target: .currentUser,
            profileNavigation: .preview,
            onPhotoTap: {},
            currentPage: $currentPage
        )
    }
    .dsCanvasBackground()
    .environment(\.userTarget, .currentUser)
    .PreviewAppEnvironment()
}

#Preview("Чужой профиль") {
    @Previewable @State var currentPage = 0
    let target = ProfileTarget.user(uuid: PreviewFixtures.otherUserUUID)

    ScrollView {
        ProfileContentView(
            user: PreviewFixtures.otherUser,
            pets: [PreviewFixtures.otherUserPet],
            orders: [],
            target: target,
            profileNavigation: .preview,
            onPhotoTap: {},
            currentPage: $currentPage
        )
    }
    .dsCanvasBackground()
    .environment(\.userTarget, target)
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    @Previewable @State var currentPage = 0

    ScrollView {
        ProfileContentView(
            user: PreviewFixtures.currentUser,
            pets: PreviewFixtures.pets,
            orders: ProfileOrdersViewModel.mock.orders,
            target: .currentUser,
            profileNavigation: .preview,
            onPhotoTap: {},
            currentPage: $currentPage
        )
    }
    .dsCanvasBackground()
    .environment(\.userTarget, .currentUser)
    .PreviewAppEnvironment(theme: .dark)
}
