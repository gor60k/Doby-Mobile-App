import SwiftUI

struct SignUpScreen: View {
    @Environment(\.dsPalette) private var palette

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
        .scrollDismissesKeyboard(.interactively)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .dsCanvasBackground()
        .tint(palette.ink)
        .errorAlert(for: viewModel)
    }
}

#Preview("Пустая форма") {
    NavigationStack {
        SignUpScreen(viewModel: .mock)
    }
    .PreviewAppEnvironment()
}

#Preview("Заполненная") {
    NavigationStack {
        SignUpScreen(viewModel: .previewFilled)
    }
    .PreviewAppEnvironment()
}
