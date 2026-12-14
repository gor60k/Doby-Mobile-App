
import SwiftUI

struct SignUpScreen: View {
    @Environment(PrimaryColorService.self) private var primaryColorService
    @Environment(SessionService.self) private var sessionService

    @State private var viewModel: AuthViewModel

    init(viewMode: AuthViewModel) {
        _viewModel = State(initialValue: viewMode)
    }

    private func register() {
        Task {
            await viewModel.register()

            if viewModel.actionError == nil {
                sessionService.setAuthenticated(true)
            }
        }
    }

    var body: some View {
        SignUpContentView(
            validation: viewModel.validation,
            actions: .init(
                register: {register()},
            ),
            email: $viewModel.email,
            password: $viewModel.password,
            confirmPassword: $viewModel.confirmPassword,
            isLoading: viewModel.isLoading
        )
        .padding(.horizontal, 16)
        .scrollDismissesKeyboard(.interactively)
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

#Preview {
    SignUpScreen(viewMode: .mock)
        .PreviewAppEnvironment()
        .environment(SessionService())
}
