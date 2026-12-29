import SwiftUI

struct ProfileContentView: View {
    let user: User
    let pets: [Pet]
    let orders: [Order]
    let target: ProfileTarget
    let isStale: Bool
    let profileNavigation: ProfileNavigation
    let onPhotoTap: (Int) -> Void
    let onQRTap: () -> Void

    @State private var selection: ProfileDetailsTab = .about

    private var isOwner: Bool { target == .currentUser }

    private var cityStatValue: String {
        let name = user.city?.name.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return name.isEmpty ? "Не указан" : name
    }

    var body: some View {
        VStack(spacing: 0) {
            ProfileHeaderView(
                photos: user.photos ?? [],
                username: user.username,
                firstName: user.firstName,
                lastName: user.lastName,
                cityName: user.city?.name,
                onPhotoTap: onPhotoTap,
                onQRTap: onQRTap
            )

            VStack(spacing: DSSpacing.lg) {
                if isStale {
                    staleWarningBanner
                        .padding(.horizontal, DSSpacing.screenHorizontal)
                }

                statsRow
                    .padding(.horizontal, DSSpacing.screenHorizontal)

                ProfilePetsView(
                    pets: pets,
                    openPetAdding: profileNavigation.openPetAdding,
                    openPetProfile: profileNavigation.openPetProfile
                )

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
                .padding(.horizontal, DSSpacing.screenHorizontal)

                if isOwner {
                    PrimaryCollapsibleSection(title: "История заказов", icon: "clock.arrow.circlepath") {
                        VStack(spacing: DSSpacing.sm) {
                            ForEach(orders, id: \.self) { order in
                                PrimaryOrderCard(order: order)
                            }
                        }
                    }
                    .padding(.horizontal, DSSpacing.screenHorizontal)
                }
            }
            .padding(.top, -DSSpacing.md)
            .padding(.bottom, DSSpacing.xxl)
        }
    }

    // MARK: - Subviews

    private var statsRow: some View {
        HStack(spacing: DSSpacing.xs) {
            DSStatTile(
                label: "Питомцы",
                value: "\(pets.count)",
                variant: .warmTint
            )

            if isOwner {
                DSStatTile(
                    label: "Заказы",
                    value: "\(orders.count)",
                    variant: .warmTint
                )
            }

            DSStatTile(
                label: "Город",
                value: cityStatValue,
                variant: .warmTint
            )
        }
    }

    private var staleWarningBanner: some View {
        Label(
            "Не удалось обновить данные",
            systemImage: "exclamationmark.triangle"
        )
        .dsTextStyle(.caption1, color: DSColors.textSecondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, DSSpacing.sm)
        .padding(.vertical, DSSpacing.xs)
        .background(
            RoundedRectangle.ds(DSRadius.xs)
                .fill(DSColors.bgGrouped)
        )
    }
}

#Preview("Мой профиль (3 питомца)") {
    ScrollView {
        ProfileContentView(
            user: PreviewFixtures.currentUser,
            pets: PreviewFixtures.pets,
            orders: ProfileOrdersViewModel.mock.orders,
            target: .currentUser,
            isStale: false,
            profileNavigation: .preview,
            onPhotoTap: { _ in },
            onQRTap: {}
        )
    }
    .ignoresSafeArea(edges: .top)
    .dsSurfaceBackground()
    .environment(\.userTarget, .currentUser)
    .PreviewAppEnvironment()
}

#Preview("Мой профиль (1 питомец)") {
    ScrollView {
        ProfileContentView(
            user: PreviewFixtures.currentUser,
            pets: [PreviewFixtures.petVarya],
            orders: ProfileOrdersViewModel.mock.orders,
            target: .currentUser,
            isStale: false,
            profileNavigation: .preview,
            onPhotoTap: { _ in },
            onQRTap: {}
        )
    }
    .ignoresSafeArea(edges: .top)
    .dsSurfaceBackground()
    .environment(\.userTarget, .currentUser)
    .PreviewAppEnvironment()
}

#Preview("Мой профиль (без питомцев)") {
    ScrollView {
        ProfileContentView(
            user: PreviewFixtures.currentUser,
            pets: [],
            orders: [],
            target: .currentUser,
            isStale: false,
            profileNavigation: .preview,
            onPhotoTap: { _ in },
            onQRTap: {}
        )
    }
    .ignoresSafeArea(edges: .top)
    .dsSurfaceBackground()
    .environment(\.userTarget, .currentUser)
    .PreviewAppEnvironment()
}

#Preview("Чужой профиль") {
    let target = ProfileTarget.user(uuid: PreviewFixtures.otherUserUUID)

    ScrollView {
        ProfileContentView(
            user: PreviewFixtures.otherUser,
            pets: [PreviewFixtures.otherUserPet],
            orders: [],
            target: target,
            isStale: false,
            profileNavigation: .preview,
            onPhotoTap: { _ in },
            onQRTap: {}
        )
    }
    .ignoresSafeArea(edges: .top)
    .dsSurfaceBackground()
    .environment(\.userTarget, target)
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    ScrollView {
        ProfileContentView(
            user: PreviewFixtures.currentUser,
            pets: PreviewFixtures.pets,
            orders: ProfileOrdersViewModel.mock.orders,
            target: .currentUser,
            isStale: false,
            profileNavigation: .preview,
            onPhotoTap: { _ in },
            onQRTap: {}
        )
    }
    .ignoresSafeArea(edges: .top)
    .dsSurfaceBackground()
    .environment(\.userTarget, .currentUser)
    .PreviewAppEnvironment(theme: .dark)
}
