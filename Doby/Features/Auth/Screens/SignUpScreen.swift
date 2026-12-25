import SwiftUI

struct SignUpScreen: View {
    @State private var viewModel: AuthViewModel

    init(viewMode: AuthViewModel) {
        _viewModel = State(initialValue: viewMode)
    }

    private func register() {
        Task {
            await viewModel.register()
        }
    }

    var body: some View {
        SignUpContentView(
            validation: viewModel.validation,
            actions: .init(
                register: { register() }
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
}
