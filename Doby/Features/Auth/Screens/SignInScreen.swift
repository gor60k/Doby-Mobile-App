import SwiftUI

struct SignInScreen: View {
    @Environment(AuthRouter.self) private var authRouter
    @Environment(\.dsPalette) private var palette

    @State private var viewModel: AuthViewModel

    init(viewModel: AuthViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private func login() {
        Task {
            await viewModel.login()
        }
    }

    var body: some View {
        SignInContentView(
            validation: viewModel.validation,
            actions: .init(
                login: login,
                openSignUp: { authRouter.push(.signUp) }
            ),
            email: $viewModel.email,
            password: $viewModel.password,
            isLoading: viewModel.isLoading
        )
        .scrollDismissesKeyboard(.interactively)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .dsCanvasBackground()
        .tint(palette.ink)
        .errorAlert(for: viewModel)
    }
}

#Preview("Пустая форма") {
    NavigationStack {
        SignInScreen(viewModel: .mock)
    }
    .environment(AuthRouter())
    .PreviewAppEnvironment()
}

#Preview("Заполненная") {
    NavigationStack {
        SignInScreen(viewModel: .previewFilled)
    }
    .environment(AuthRouter())
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    NavigationStack {
        SignInScreen(viewModel: .previewFilled)
    }
    .environment(AuthRouter())
    .PreviewAppEnvironment(theme: .dark)
}
