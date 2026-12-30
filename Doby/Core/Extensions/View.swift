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
    let isLoading: Bool

    @State private var shimmerOffset: CGFloat = -1

    func body(content: Content) -> some View {
        content
            .overlay {
                if isLoading {
                    RoundedRectangle.ds(DSRadius.xs)
                        .fill(DSColors.bgGrouped)
                        .overlay {
                            GeometryReader { proxy in
                                LinearGradient(
                                    colors: [
                                        .clear,
                                        .white.opacity(0.22),
                                        .clear
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                .frame(width: proxy.size.width * 0.35)
                                .offset(x: proxy.size.width * shimmerOffset)
                            }
                            .clipped()
                        }
                        .onAppear {
                            shimmerOffset = -1
                            withAnimation(
                                .linear(duration: 1.4)
                                    .repeatForever(autoreverses: false)
                            ) {
                                shimmerOffset = 2
                            }
                        }
                        .onDisappear {
                            shimmerOffset = -1
                        }
                }
            }
    }
}

extension View {
    func loadingPlaceholder(isLoading: Bool) -> some View {
        modifier(LoadingPlaceholder(isLoading: isLoading))
    }
}

extension View {
    func errorAlert(_ error: Binding<Error?>) -> some View {
        alert(
            "Ошибка",
            isPresented: Binding(
                get: { error.wrappedValue != nil },
                set: { if !$0 { error.wrappedValue = nil } }
            ),
            presenting: error.wrappedValue
        ) { _ in
            Button("ОК", role: .cancel) {}
        } message: { error in
            let local = error as? any LocalizedError
            Text([local?.errorDescription ?? error.localizedDescription, local?.recoverySuggestion]
                .compactMap { $0 }
                .joined(separator: "\n"))
        }
    }

    @MainActor
    func errorAlert(for viewModel: ViewModel) -> some View {
        errorAlert(
            Binding(
                get: { viewModel.actionError },
                set: { newValue in
                    if newValue == nil {
                        viewModel.clearActionError()
                    }
                }
            )
        )
    }
}

extension View {
    func section<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .padding(.horizontal)
            .padding(.bottom, 10)
    }
}
