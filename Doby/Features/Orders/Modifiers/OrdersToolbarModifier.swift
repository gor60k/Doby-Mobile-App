import SwiftUI

struct OrdersToolbarModifier: ViewModifier {
    @Environment(\.dsPalette) private var palette

    let onAddTap: () -> Void

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Новый заказ", systemImage: "plus", action: onAddTap)
                        .tint(palette.ink)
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
