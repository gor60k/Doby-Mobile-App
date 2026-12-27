import SwiftUI

struct OrdersTopBarModifier: ViewModifier {
    @Binding var selectedTab: Int

    private let titles = [
        0: "Передержка",
        1: "Выгул",
        2: "Няня"
    ]

    func body(content: Content) -> some View {
        content
            .safeAreaBar(edge: .top) {
                DSSegmentedControl(
                    selection: $selectedTab,
                    options: [0, 1, 2],
                    title: { titles[$0] ?? "" }
                )
                .padding(.horizontal, DSSpacing.screenHorizontal)
                .padding(.bottom, DSSpacing.xs)
            }
    }
}

extension View {
    func ordersTopBar(selectedTab: Binding<Int>) -> some View {
        self.modifier(OrdersTopBarModifier(selectedTab: selectedTab))
    }
}
