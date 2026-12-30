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
    let onRefresh: (@MainActor @Sendable () async -> Void)?

    @State private var selection: ProfileDetailsTab = .about

    init(
        user: User,
        pets: [Pet],
        orders: [Order],
        target: ProfileTarget,
        isStale: Bool,
        profileNavigation: ProfileNavigation,
        onPhotoTap: @escaping (Int) -> Void,
        onQRTap: @escaping () -> Void,
        onRefresh: (@MainActor @Sendable () async -> Void)? = nil
    ) {
        self.user = user
        self.pets = pets
        self.orders = orders
        self.target = target
        self.isStale = isStale
        self.profileNavigation = profileNavigation
        self.onPhotoTap = onPhotoTap
        self.onQRTap = onQRTap
        self.onRefresh = onRefresh
    }

    private var isOwner: Bool { target == .currentUser }

    private var cityStatValue: String {
        let name = user.city?.name.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return name.isEmpty ? "Не указан" : name
    }

    var body: some View {
        ProfileParallaxScrollView(
            heroHeight: 320,
            onRefresh: onRefresh
        ) {
            ProfileHeroMediaView(
                photos: user.photos ?? [],
                firstName: user.firstName,
                lastName: user.lastName,
                height: 320,
                onPhotoTap: onPhotoTap
            )
        } headerCard: { isCompact in
            ProfileIdentityCardView(
                username: user.username,
                firstName: user.firstName,
                lastName: user.lastName,
                cityName: user.city?.name,
                isCompact: isCompact,
                onQRTap: onQRTap
            )
        } content: {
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
    NavigationStack {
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
    .dsSurfaceBackground()
    .environment(\.userTarget, .currentUser)
    .PreviewAppEnvironment()
}

#Preview("Мой профиль (1 питомец)") {
    NavigationStack {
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
    .dsSurfaceBackground()
    .environment(\.userTarget, .currentUser)
    .PreviewAppEnvironment()
}

#Preview("Мой профиль (без питомцев)") {
    NavigationStack {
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
    .dsSurfaceBackground()
    .environment(\.userTarget, .currentUser)
    .PreviewAppEnvironment()
}

#Preview("Чужой профиль") {
    let target = ProfileTarget.user(uuid: PreviewFixtures.otherUserUUID)

    NavigationStack {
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
    .dsSurfaceBackground()
    .environment(\.userTarget, target)
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    NavigationStack {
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
    .dsSurfaceBackground()
    .environment(\.userTarget, .currentUser)
    .PreviewAppEnvironment(theme: .dark)
}
