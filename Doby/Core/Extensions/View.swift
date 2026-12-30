import SwiftUI

private struct PreviewAppEnvironmentContainer<Content: View>: View {
    @State private var container: AppContainer
    @State private var themeService: ThemeService
    @State private var primaryColorService: PrimaryColorService
    private let content: Content

    init(
        theme: AppTheme,
        primaryColor: AppPrimaryColor,
        container: AppContainer?,
        content: Content
    ) {
        self._container = State(initialValue: container ?? AppContainer.makePreview())
        self._themeService = State(initialValue: ThemeService(theme: theme, defaults: nil))
        self._primaryColorService = State(initialValue: PrimaryColorService(primaryColor: primaryColor, defaults: nil))
        self.content = content
    }

    var body: some View {
        content
            .appEnvironment(
                container: container,
                themeService: themeService,
                primaryColorService: primaryColorService
            )
    }
}

extension View {
    @MainActor
    func PreviewAppEnvironment(
        theme: AppTheme = .system,
        primaryColor: AppPrimaryColor = .yellow,
        container: AppContainer? = nil
    ) -> some View {
        PreviewAppEnvironmentContainer(
            theme: theme,
            primaryColor: primaryColor,
            container: container,
            content: self
        )
    }

    @MainActor
    func appEnvironment(
        container: AppContainer,
        themeService: ThemeService,
        primaryColorService: PrimaryColorService
    ) -> some View {
        self
            .environment(container)

            .environment(container.petStorage)
            .environment(container.userStorage)
            .environment(container.cityStorage)

            .environment(container.sessionService)

            .environment(themeService)
            .environment(primaryColorService)
            .environment(\.dsPalette, primaryColorService.palette)

            .preferredColorScheme(themeService.colorScheme)
    }
}

struct LoadingPlaceholder: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    let isLoading: Bool
    let cornerRadius: CGFloat

    @State private var shimmerProgress: CGFloat = 0

    private var highlightColor: Color {
        colorScheme == .light ? Color.white.opacity(0.72) : Color.white.opacity(0.18)
    }

    func body(content: Content) -> some View {
        content
            .overlay {
                if isLoading {
                    RoundedRectangle.ds(cornerRadius)
                        .fill(DSColors.bgGrouped)
                        .overlay {
                            if !reduceMotion {
                                GeometryReader { proxy in
                                    let bandWidth = max(proxy.size.width * 0.45, 80)
                                    LinearGradient(
                                        colors: [
                                            .clear,
                                            highlightColor,
                                            .clear
                                        ],
                                        startPoint: UnitPoint(x: 0, y: 0.35),
                                        endPoint: UnitPoint(x: 1, y: 0.65)
                                    )
                                    .frame(width: bandWidth)
                                    .offset(x: shimmerProgress * (proxy.size.width + bandWidth) - bandWidth)
                                }
                                .clipShape(RoundedRectangle.ds(cornerRadius))
                            }
                        }
                        .transition(.opacity)
                        .onAppear {
                            guard !reduceMotion else { return }
                            shimmerProgress = 0
                            withAnimation(
                                .linear(duration: DSMotion.shimmerDuration)
                                    .repeatForever(autoreverses: false)
                            ) {
                                shimmerProgress = 1
                            }
                        }
                        .onDisappear {
                            shimmerProgress = 0
                        }
                }
            }
            .animation(
                DSMotion.resolved(DSMotion.fast, reduceMotion: reduceMotion),
                value: isLoading
            )
    }
}

extension View {
    func loadingPlaceholder(
        isLoading: Bool,
        cornerRadius: CGFloat = DSRadius.xs
    ) -> some View {
        modifier(LoadingPlaceholder(isLoading: isLoading, cornerRadius: cornerRadius))
    }
}

extension View {
    func errorAlert(
        _ error: Binding<Error?>,
        retryAction: (() -> Void)? = nil
    ) -> some View {
        let isPresented = error.wrappedValue != nil

        return alert(
            "Ошибка",
            isPresented: Binding(
                get: { error.wrappedValue != nil },
                set: { if !$0 { error.wrappedValue = nil } }
            ),
            presenting: error.wrappedValue
        ) { currentError in
            if let retryAction, AppError.from(currentError).isRetryable {
                Button("Повторить") {
                    retryAction()
                }
                Button("Отмена", role: .cancel) {}
            } else {
                Button("ОК", role: .cancel) {}
            }
        } message: { error in
            let local = error as? any LocalizedError
            Text([local?.errorDescription ?? error.localizedDescription, local?.recoverySuggestion]
                .compactMap { $0 }
                .joined(separator: "\n"))
        }
        .sensoryFeedback(trigger: isPresented) { oldValue, newValue in
            (!oldValue && newValue) ? .error : nil
        }
    }

    @MainActor
    func errorAlert(
        for viewModel: ViewModel,
        retryAction: (() -> Void)? = nil
    ) -> some View {
        errorAlert(
            Binding(
                get: { viewModel.actionError },
                set: { newValue in
                    if newValue == nil {
                        viewModel.clearActionError()
                    }
                }
            ),
            retryAction: retryAction
        )
    }
}

extension View {
    func section<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .padding(.horizontal)
            .padding(.bottom, 10)
    }

    @ViewBuilder
    func optionalMatchedTransitionSource(
        id: some Hashable,
        in namespace: Namespace.ID?
    ) -> some View {
        if let namespace {
            matchedTransitionSource(id: id, in: namespace)
        } else {
            self
        }
    }
}
