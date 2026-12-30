import SwiftUI

struct OrdersScreen: View {
    @State private var selectedTab = 0
    @State private var viewModel = OrdersViewModel()

    let openOrderTypes: () -> Void
    let openSitters: (OrderType) -> Void

    init(
        openOrderTypes: @escaping () -> Void,
        openSitters: @escaping (OrderType) -> Void
    ) {
        self.openOrderTypes = openOrderTypes
        self.openSitters = openSitters
    }

    var body: some View {
        PrimaryTabsPager(
            selectedIndex: $selectedTab,
            pageCount: 3
        ) {
            OrdersListView(orderType: .boarding, orders: viewModel.orders)

            OrdersListView(orderType: .walking, orders: viewModel.orders)

            OrdersListView(orderType: .daycare, orders: viewModel.orders)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .dsCanvasBackground()
        .navigationTitle("Заказы")
        .navigationBarTitleDisplayMode(.inline)
        .ordersToolbar(
            onAddTap: { openOrderTypes() }
        )
        .ordersTopBar(selectedTab: $selectedTab)
    }
}

#Preview("Заказы") {
    NavigationStack {
        OrdersScreen(
            openOrderTypes: {},
            openSitters: { _ in }
        )
    }
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    NavigationStack {
        OrdersScreen(
            openOrderTypes: {},
            openSitters: { _ in }
        )
    }
    .PreviewAppEnvironment(theme: .dark)
}
