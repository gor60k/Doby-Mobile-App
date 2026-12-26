import SwiftUI

struct SignUpScreen: View {
    @State private var viewModel: AuthViewModel

    init(viewModel: AuthViewModel) {
        _viewModel = State(initialValue: viewModel)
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
        .errorAlert(for: viewModel)
    }
}

#Preview {
    SignUpScreen(viewModel: .mock)
        .PreviewAppEnvironment()
}
