import SwiftUI

/// Анимированный экран загрузки при каждом холодном старте приложения:
/// `Doby` -> `Do` плавно смещается вверх и раскрывается в `Dog`, `by` смещается вниз и раскрывается в `Baby`.
/// Анимация всегда проигрывается полностью, независимо от скорости загрузки данных.
struct AppLaunchSplashView: View {
    private enum Phase {
        case initial
        case joined
        case split
        case expanded
        case exiting
    }

    @Environment(\.dsPalette) private var palette
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let onFinished: () -> Void

    @Namespace private var wordNamespace
    @State private var phase: Phase = .initial
    @State private var didFinish = false

    private let wordFont: Font = .system(size: 54, weight: .bold, design: .rounded)

    private var isSplitOrLater: Bool {
        switch phase {
        case .split, .expanded, .exiting:
            true
        case .initial, .joined:
            false
        }
    }

    private var isExpandedOrLater: Bool {
        switch phase {
        case .expanded, .exiting:
            true
        case .initial, .joined, .split:
            false
        }
    }

    private var glowOpacity: Double {
        switch phase {
        case .initial:
            0
        case .joined:
            colorScheme == .dark ? 0.14 : 0.12
        case .split, .expanded:
            colorScheme == .dark ? 0.22 : 0.18
        case .exiting:
            0
        }
    }

    private var contentOpacity: Double {
        switch phase {
        case .initial, .exiting:
            0
        case .joined, .split, .expanded:
            1
        }
    }

    private var containerScale: CGFloat {
        guard !reduceMotion else { return 1 }
        switch phase {
        case .initial:
            return 0.94
        case .joined, .split, .expanded:
            return 1
        case .exiting:
            return 1.04
        }
    }

    var body: some View {
        ZStack {
            DSColors.bgCanvas
                .ignoresSafeArea()

            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            palette.primary.opacity(glowOpacity),
                            palette.primary.opacity(0)
                        ],
                        center: .center,
                        startRadius: 12,
                        endRadius: 200
                    )
                )
                .frame(width: 400, height: 400)
                .blur(radius: 16)
                .allowsHitTesting(false)

            wordmark
                .opacity(contentOpacity)
                .scaleEffect(containerScale)
        }
        .opacity(phase == .exiting ? 0 : 1)
        .ignoresSafeArea()
        .allowsHitTesting(phase != .exiting)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Doby — Dog Baby")
        .task {
            await runAnimationTimeline()
        }
    }

    // MARK: - Wordmark

    @ViewBuilder
    private var wordmark: some View {
        if reduceMotion {
            reducedMotionWordmark
        } else {
            animatedWordmark
        }
    }

    @ViewBuilder
    private var animatedWordmark: some View {
        if !isSplitOrLater {
            HStack(spacing: 0) {
                Text("Do")
                    .font(wordFont)
                    .foregroundStyle(DSColors.textPrimary)
                    .matchedGeometryEffect(id: "doPart", in: wordNamespace, properties: .position)

                Text("by")
                    .font(wordFont)
                    .foregroundStyle(DSColors.textPrimary)
                    .matchedGeometryEffect(id: "byPart", in: wordNamespace, properties: .position)
            }
        } else {
            VStack(spacing: DSSpacing.xs) {
                HStack(spacing: 0) {
                    Text("Do")
                        .font(wordFont)
                        .foregroundStyle(palette.ink)
                        .matchedGeometryEffect(id: "doPart", in: wordNamespace, properties: .position)

                    if isExpandedOrLater {
                        Text("g")
                            .font(wordFont)
                            .foregroundStyle(DSColors.textPrimary)
                            .transition(
                                .opacity.combined(
                                    with: .scale(scale: 0.78, anchor: .leading)
                                )
                            )
                    }
                }

                HStack(spacing: 0) {
                    if isExpandedOrLater {
                        Text("Ba")
                            .font(wordFont)
                            .foregroundStyle(DSColors.textPrimary)
                            .transition(
                                .opacity.combined(
                                    with: .scale(scale: 0.78, anchor: .trailing)
                                )
                            )
                    }

                    Text("by")
                        .font(wordFont)
                        .foregroundStyle(palette.ink)
                        .matchedGeometryEffect(id: "byPart", in: wordNamespace, properties: .position)
                }
            }
        }
    }

    @ViewBuilder
    private var reducedMotionWordmark: some View {
        if !isExpandedOrLater {
            Text("Doby")
                .font(wordFont)
                .foregroundStyle(DSColors.textPrimary)
                .transition(.opacity)
        } else {
            VStack(spacing: DSSpacing.xs) {
                HStack(spacing: 0) {
                    Text("Do")
                        .foregroundStyle(palette.ink)
                    Text("g")
                        .foregroundStyle(DSColors.textPrimary)
                }
                .font(wordFont)

                HStack(spacing: 0) {
                    Text("Ba")
                        .foregroundStyle(DSColors.textPrimary)
                    Text("by")
                        .foregroundStyle(palette.ink)
                }
                .font(wordFont)
            }
            .transition(.opacity)
        }
    }

    // MARK: - Timeline

    private func runAnimationTimeline() async {
        guard !didFinish else { return }

        if reduceMotion {
            withAnimation(.easeInOut(duration: 0.2)) {
                phase = .joined
            }

            try? await Task.sleep(for: .milliseconds(550))
            guard !Task.isCancelled else { return }

            withAnimation(.easeInOut(duration: 0.28)) {
                phase = .expanded
            }

            try? await Task.sleep(for: .milliseconds(800))
            guard !Task.isCancelled else { return }

            withAnimation(.easeInOut(duration: 0.25)) {
                phase = .exiting
            }

            try? await Task.sleep(for: .milliseconds(270))
            guard !Task.isCancelled else { return }
            finishIfNeeded()
            return
        }

        // 1. Появление «Doby»
        withAnimation(DSMotion.entrance) {
            phase = .joined
        }

        try? await Task.sleep(for: .milliseconds(440))
        guard !Task.isCancelled else { return }

        // 2. «Do» уходит чуть вверх, «by» — чуть вниз
        withAnimation(.spring(response: 0.48, dampingFraction: 0.82)) {
            phase = .split
        }

        try? await Task.sleep(for: .milliseconds(340))
        guard !Task.isCancelled else { return }

        // 3. Из «Do» раскрывается «Dog», из «by» — «Baby»
        withAnimation(.spring(response: 0.48, dampingFraction: 0.84)) {
            phase = .expanded
        }

        try? await Task.sleep(for: .milliseconds(850))
        guard !Task.isCancelled else { return }

        // 4. Мягкий уход экрана загрузки к интерфейсу приложения
        withAnimation(DSMotion.entrance) {
            phase = .exiting
        }

        try? await Task.sleep(for: .milliseconds(320))
        guard !Task.isCancelled else { return }
        finishIfNeeded()
    }

    private func finishIfNeeded() {
        guard !didFinish else { return }
        didFinish = true
        onFinished()
    }
}

#Preview("Светлая") {
    AppLaunchSplashView(onFinished: {})
        .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    AppLaunchSplashView(onFinished: {})
        .PreviewAppEnvironment(theme: .dark)
}
