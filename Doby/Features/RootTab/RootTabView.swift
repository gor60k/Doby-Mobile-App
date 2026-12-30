import SwiftUI

struct RootTabView: View {
    @Environment(\.dsPalette) private var palette

    @State private var selectedTab: RootTab = .pet
    @State private var pendingProfileUUID: String?

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab(RootTab.pet.title, image: RootTab.pet.icon.assetName, value: RootTab.pet) {
                PetStack()
            }

            Tab(RootTab.orders.title, image: RootTab.orders.icon.assetName, value: RootTab.orders) {
                OrdersStack()
            }

            Tab(RootTab.chat.title, image: RootTab.chat.icon.assetName, value: RootTab.chat) {
                ChatStack()
            }

            Tab(RootTab.profile.title, image: RootTab.profile.icon.assetName, value: RootTab.profile) {
                ProfileStack(pendingProfileUUID: $pendingProfileUUID)
            }
        }
        .tint(palette.ink)
        .onOpenURL { url in
            guard let deepLink = DeepLinkManager.parse(url: url) else { return }

            switch deepLink {
            case .profile(let uuid):
                selectedTab = .profile
                pendingProfileUUID = uuid
            }
        }
    }
}

#Preview("Приложение") {
    RootTabView()
        .PreviewAppEnvironment()
}

#Preview("Тёмная · Небесный") {
    RootTabView()
        .PreviewAppEnvironment(theme: .dark, primaryColor: .blue)
}
