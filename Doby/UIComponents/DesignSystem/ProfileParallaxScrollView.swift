import SwiftUI

/// Универсальный контейнер профиля с параллакс-эффектом (фото остаётся на месте,
/// контент наезжает поверх него) и закрепляемым компактным стеклянным хедером поверх всего контента.
struct ProfileParallaxScrollView<Hero: View, HeaderCard: View, Content: View>: View {
    let heroHeight: CGFloat
    let cardOverlap: CGFloat
    let onRefresh: (@MainActor @Sendable () async -> Void)?
    @ViewBuilder let hero: () -> Hero
    @ViewBuilder let headerCard: (_ isCompact: Bool) -> HeaderCard
    @ViewBuilder let content: () -> Content

    @State private var scrollOffset: CGFloat = 0
    @State private var topSafeArea: CGFloat = 0
    @State private var expandedCardHeight: CGFloat = 84

    init(
        heroHeight: CGFloat,
        cardOverlap: CGFloat = 28,
        onRefresh: (@MainActor @Sendable () async -> Void)? = nil,
        @ViewBuilder hero: @escaping () -> Hero,
        @ViewBuilder headerCard: @escaping (_ isCompact: Bool) -> HeaderCard,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.heroHeight = heroHeight
        self.cardOverlap = cardOverlap
        self.onRefresh = onRefresh
        self.hero = hero
        self.headerCard = headerCard
        self.content = content
    }

    var body: some View {
        let pinnedLocalY = DSSpacing.xxs
        let initialLocalY = (heroHeight - cardOverlap) - topSafeArea
        let pinThreshold = max(0, initialLocalY - pinnedLocalY)
        let isCompact = scrollOffset >= max(0, pinThreshold - DSSpacing.md)
        let currentCardY = max(pinnedLocalY, initialLocalY - scrollOffset)
        let contentTopPadding = max(0, expandedCardHeight - cardOverlap) + DSSpacing.sm

        ZStack(alignment: .top) {
            scrollView(contentTopPadding: contentTopPadding)
                .ignoresSafeArea(edges: .top)

            headerCard(isCompact)
                .padding(.horizontal, DSSpacing.screenHorizontal)
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.size.height
                } action: { newHeight in
                    if !isCompact, newHeight > 0 {
                        expandedCardHeight = newHeight
                    }
                }
                .offset(y: currentCardY)
                .zIndex(10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.safeAreaInsets.top
        } action: { newInset in
            topSafeArea = newInset
        }
    }

    // MARK: - ScrollView

    @ViewBuilder
    private func scrollView(contentTopPadding: CGFloat) -> some View {
        let baseScroll = ScrollView {
            VStack(spacing: 0) {
                hero()
                    .frame(maxWidth: .infinity)
                    .frame(height: heroHeight)
                    .offset(y: max(0, scrollOffset))
                    .clipped()
                    .opacity(scrollOffset > heroHeight + DSSpacing.xl ? 0 : 1)
                    .zIndex(0)

                content()
                    .padding(.top, contentTopPadding)
                    .padding(.bottom, DSSpacing.xxl)
                    .frame(maxWidth: .infinity, alignment: .top)
                    .background(DSColors.bgSurface)
                    .zIndex(1)
            }
        }
        .scrollIndicators(.hidden)
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.contentOffset.y
        } action: { _, newOffset in
            scrollOffset = newOffset
        }

        if let onRefresh {
            baseScroll.refreshable {
                await onRefresh()
            }
        } else {
            baseScroll
        }
    }
}
