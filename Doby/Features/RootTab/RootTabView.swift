import SwiftUI

struct RootTabView: View {
    @Environment(PrimaryColorService.self) var primaryColorService
    
    @State private var selectedTab: RootTab = .pet
    @State private var pendingProfileUUID: String?

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab(RootTab.pet.title, systemImage: RootTab.pet.icon, value: RootTab.pet) {
                PetStack()
            }

            Tab(RootTab.orders.title, systemImage: RootTab.orders.icon, value: RootTab.orders) {
                OrdersStack()
            }

            Tab(RootTab.chat.title, systemImage: RootTab.chat.icon, value: RootTab.chat) {
                ChatStack()
            }

            Tab(RootTab.profile.title, systemImage: RootTab.profile.icon, value: RootTab.profile) {
                ProfileStack(pendingProfileUUID: $pendingProfileUUID)
            }
        }
        .tint(primaryColorService.primaryColor.color)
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

#Preview {
    RootTabView()
        .PreviewAppEnvironment()
}
