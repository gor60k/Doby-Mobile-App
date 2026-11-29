import SwiftUI
import AuthenticationServices

struct SignInScreen: View {
    @Environment(PrimaryColorService.self) private var primaryColorService
    @Environment(SessionService.self) private var sessionService
    @Environment(AuthRouter.self) private var authRouter

    @State private var viewModel: AuthViewModel

    init(viewModel: AuthViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private func login() {
        Task {
            await viewModel.login()

            if viewModel.actionError == nil {
                sessionService.setAuthenticated(true)
            }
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
        .errorAlert(
            Binding(
                get: {
                    viewModel.actionError
                },
                set: { newValue in
                    if newValue == nil {
                        viewModel.clearActionError()
                    }
                }
            )
        )
    }
}
