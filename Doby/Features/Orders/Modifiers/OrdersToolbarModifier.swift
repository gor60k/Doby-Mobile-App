import SwiftUI

struct OrdersToolbarModifier: ViewModifier {
    let onAddTap: () -> Void

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Новый заказ", systemImage: "plus", action: onAddTap)
                        .foregroundStyle(DSColors.textPrimary)
                        .tint(DSColors.textPrimary)
                }
            }
    }
}

extension View {
    func ordersToolbar(
        onAddTap: @escaping () -> Void
    ) -> some View {
        self.modifier(OrdersToolbarModifier(onAddTap: onAddTap))
    }
}
