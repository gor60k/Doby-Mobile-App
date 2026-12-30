import SwiftUI

/// Универсальный контейнер профиля с параллакс-эффектом (фото остаётся на месте,
/// растягивается при pull-down, контент наезжает поверх него) и закрепляемым компактным стеклянным хедером.
struct ProfileParallaxScrollView<Hero: View, HeaderCard: View, Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let heroHeight: CGFloat
    let cardOverlap: CGFloat
    let onRefresh: (@MainActor @Sendable () async -> Void)?
    @ViewBuilder let hero: () -> Hero
    @ViewBuilder let headerCard: (_ isCompact: Bool) -> HeaderCard
    @ViewBuilder let content: () -> Content

    @State private var scrollOffset: CGFloat = 0
    @State private var expandedCardHeight: CGFloat = 84
    @State private var isCompact = false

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
        GeometryReader { outerProxy in
            let topSafeArea = outerProxy.safeAreaInsets.top
            let pinnedLocalY = DSSpacing.xxs
            let initialLocalY = (heroHeight - cardOverlap) - topSafeArea
            let pinThreshold = max(0, initialLocalY - pinnedLocalY)
            let currentCardY = max(pinnedLocalY, initialLocalY - scrollOffset)
            let contentTopPadding = max(0, expandedCardHeight - cardOverlap) + DSSpacing.sm

            ZStack(alignment: .top) {
                scrollView(
                    contentTopPadding: contentTopPadding,
                    pinThreshold: pinThreshold
                )
                .ignoresSafeArea(edges: .top)

                headerCard(isCompact)
                    .padding(.horizontal, DSSpacing.screenHorizontal)
                    .onGeometryChange(for: CGFloat.self) { proxy in
                        proxy.size.height
                    } action: { newHeight in
                        if !isCompact, newHeight > 0, abs(expandedCardHeight - newHeight) > 0.5 {
                            expandedCardHeight = newHeight
                        }
                    }
                    .offset(y: currentCardY)
                    .zIndex(10)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }

    // MARK: - ScrollView

    @ViewBuilder
    private func scrollView(
        contentTopPadding: CGFloat,
        pinThreshold: CGFloat
    ) -> some View {
        let overscroll = reduceMotion ? 0 : max(0, -scrollOffset)
        let stretchScale = 1 + (overscroll / max(heroHeight, 1))
        let fadeStart = heroHeight * 0.72
        let fadeRange = max(1, heroHeight * 0.35)
        let heroOpacity = max(0, min(1, 1 - (scrollOffset - fadeStart) / fadeRange))

        let baseScroll = ScrollView {
            VStack(spacing: 0) {
                hero()
                    .frame(maxWidth: .infinity)
                    .frame(height: heroHeight)
                    .scaleEffect(stretchScale, anchor: .bottom)
                    .offset(y: reduceMotion ? 0 : max(0, scrollOffset))
                    .opacity(heroOpacity)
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
            updateCompactState(for: newOffset, pinThreshold: pinThreshold)
        }

        if let onRefresh {
            baseScroll.refreshable {
                await onRefresh()
            }
        } else {
            baseScroll
        }
    }

    private func updateCompactState(for offset: CGFloat, pinThreshold: CGFloat) {
        let enterThreshold = max(0, pinThreshold - DSSpacing.md)
        let exitThreshold = max(0, enterThreshold - DSSpacing.sm)

        if !isCompact, offset >= enterThreshold {
            isCompact = true
        } else if isCompact, offset <= exitThreshold {
            isCompact = false
        }
    }
}
