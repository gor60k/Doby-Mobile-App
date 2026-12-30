import SwiftUI

struct ProfileContentView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let user: User
    let pets: [Pet]
    let orders: [Order]
    let target: ProfileTarget
    let isStale: Bool
    let staleError: Error?
    let isRefreshing: Bool
    let heroTransitionNamespace: Namespace.ID?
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
        staleError: Error? = nil,
        isRefreshing: Bool = false,
        heroTransitionNamespace: Namespace.ID? = nil,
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
        self.staleError = staleError
        self.isRefreshing = isRefreshing
        self.heroTransitionNamespace = heroTransitionNamespace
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
            heroHeight: 380,
            onRefresh: onRefresh
        ) {
            ProfileHeroMediaView(
                photos: user.photos ?? [],
                firstName: user.firstName,
                lastName: user.lastName,
                height: 380,
                onPhotoTap: onPhotoTap
            )
            .optionalMatchedTransitionSource(id: "heroGallery", in: heroTransitionNamespace)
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
                    .padding(.horizontal, DSSpacing.screenHorizontal)
                }

                statsRow
                    .padding(.horizontal, DSSpacing.screenHorizontal)

                ProfilePetsView(
                    pets: pets,
                    openPetAdding: profileNavigation.openPetAdding,
                    openPetProfile: profileNavigation.openPetProfile
                )

                PrimaryCollapsibleSection(title: "Подробнее", icon: .profileAbout) {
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
                    PrimaryCollapsibleSection(title: "История заказов", icon: .profileHistory) {
                        VStack(spacing: DSSpacing.sm) {
                            ForEach(orders, id: \.self) { order in
                                PrimaryOrderCard(order: order)
                            }
                        }
                    }
                    .padding(.horizontal, DSSpacing.screenHorizontal)
                }
            }
            .animation(
                DSMotion.resolved(DSMotion.standard, reduceMotion: reduceMotion),
                value: isStale
            )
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
