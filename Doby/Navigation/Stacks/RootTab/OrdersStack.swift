import SwiftUI

struct OrdersStack: View {
    @Environment(AppContainer.self) private var appContainer
    
    @State private var ordersRouter = OrdersRouter()
    
    // MARK: - структуры навигации
    private var profileNavigation: ProfileNavigation {
        ProfileNavigation(
            openSettings: {},
            openPetAdding: {},
            openPetProfile: { id in
                ordersRouter.push(.petProfile(id: id))
            }
        )
    }
    
    // MARK: - тело стака
    var body: some View {
        NavigationStack(path: $ordersRouter.path) {
            OrdersScreen(
                openOrderTypes: { ordersRouter.push(.orderTypes) },
                openSitters: { orderType in ordersRouter.push(.sitters(orderType)) }
            )
            .navigationDestination(for: OrdersRoute.self) { route in
                switch route {
                case .orderTypes:
                    OrdersChooseScreen(
                        openSitters: { orderType in ordersRouter.push(.sitters(orderType)) }
                    )
                case .sitters(let orderType):
                    OrdersSitterScreen(orderType: orderType)
                case .profile(let uuid):
                    createProfileScreen(target: .user(uuid: uuid))
                case .petProfile(let id):
                    createPetProfileScreen(petId: id)
                case .chatRoom:
                    ChatRoomScreen()
                }
            }
        }
        .environment(ordersRouter)
    }
}

// MARK: - фабрика экранов
extension OrdersStack {
    func createProfileScreen(target: ProfileTarget) -> ProfileScreen {
        ProfileScreen(
            viewModel: appContainer.makeProfileViewModel(with: target),
            ordersViewModel: appContainer.makeProfileOrdersViewModel(),
            profileNavigation: profileNavigation
        )
    }
    
    func createPetProfileScreen(petId: Int) -> PetProfileScreen {
        PetProfileScreen(
            viewModel: appContainer.makePetProfileViewModel(petId: petId),
            openSettings: { _ in }
        )
    }
}
