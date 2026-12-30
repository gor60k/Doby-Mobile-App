import SwiftUI

struct OrdersListView: View {
    let orderType: OrderType
    let orders: [Order]

    private var filteredOrders: [Order] {
        orders.filter { $0.type == orderType }
    }

    var body: some View {
        ScrollView {
            if filteredOrders.isEmpty {
                PrimaryEmptyView(
                    icon: "list.bullet.clipboard",
                    title: "Заказов пока нет",
                    description: "Здесь появятся активные и завершённые заказы",
                    buttonTitle: "",
                    buttonIcon: "",
                    action: {}
                )
                .containerRelativeFrame(.vertical)
            } else {
                LazyVStack(spacing: DSSpacing.sm) {
                    ForEach(filteredOrders, id: \.self) { order in
                        PrimaryOrderCard(order: order)
                    }
                }
                .padding(.horizontal, DSSpacing.screenHorizontal)
                .padding(.vertical, DSSpacing.sm)
            }
        }
    }
}

#Preview("Передержка") {
    OrdersListView(
        orderType: .boarding,
        orders: OrdersViewModel().orders
    )
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}

#Preview("Пустой список") {
    OrdersListView(
        orderType: .walking,
        orders: []
    )
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    OrdersListView(
        orderType: .boarding,
        orders: OrdersViewModel().orders
    )
    .dsCanvasBackground()
    .PreviewAppEnvironment(theme: .dark)
}
