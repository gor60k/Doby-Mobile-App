import SwiftUI

struct ProfileQRScreen: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.dsPalette) private var palette

    @Binding var showQRSheet: Bool

    @State private var viewModel: ProfileQRViewModel?
    @State private var showScanner = false
    @State private var invalidQRMessage: String?

    let userUUID: String
    let userImageURL: String?

    let onScanCompleted: () -> Void

    private var qrCodeImage: UIImage? {
        viewModel?.qrImage
    }

    init(
        showQRSheet: Binding<Bool>,
        userUUID: String,
        userImageURL: String?,
        onScanCompleted: @escaping () -> Void
    ) {
        self._showQRSheet = showQRSheet
        self.userUUID = userUUID
        self.userImageURL = userImageURL
        self.onScanCompleted = onScanCompleted
    }

    var body: some View {
        ZStack {
            DSColors.bgCanvas
                .ignoresSafeArea()

            VStack(spacing: 0) {
                topBar

                Spacer(minLength: DSSpacing.md)

                // Единая фокусная карточка с аватаром на верхней кромке
                ZStack(alignment: .top) {
                    ProfileQRImageView(qrCodeImage: qrCodeImage)
                        .padding(.top, 40)

                    ProfileQRAvatarView(avatarURL: viewModel?.avatarURL)
                }
                .padding(.horizontal, DSSpacing.xl)

                Spacer(minLength: DSSpacing.lg)

                ProfileQRBottomView(
                    showScanner: $showScanner,
                    shareURL: viewModel?.shareURL
                )
            }
            .background(palette.soft)
        }
        .fullScreenCover(isPresented: $showScanner) {
            PrimaryQRScannerView(
                onScan: handleScannedCode(_:),
                onClose: {
                    showScanner = false
                }
            )
        }
        .alert(
            "Неверный QR-код",
            isPresented: Binding(
                get: { invalidQRMessage != nil },
                set: { if !$0 { invalidQRMessage = nil } }
            ),
            presenting: invalidQRMessage
        ) { _ in
            Button("ОК", role: .cancel) {}
        } message: { message in
            Text(message)
        }
        .task {
            if viewModel == nil {
                viewModel = ProfileQRViewModel(
                    userUUID: userUUID,
                    userImageURL: userImageURL
                )
            }
        }
    }

    private var topBar: some View {
        HStack {
            Spacer()

            UtilityButton(
                action: { showQRSheet = false },
                icon: "xmark",
                variant: .surface
            )
            .accessibilityLabel("Закрыть")
        }
        .padding(.horizontal, DSSpacing.xl)
        .padding(.top, DSSpacing.xs)
    }

    private func handleScannedCode(_ code: String) {
        showScanner = false

        guard let url = URL(string: code.trimmingCharacters(in: .whitespacesAndNewlines)),
              DeepLinkManager.parse(url: url) != nil else {
            invalidQRMessage = "Отсканированный QR-код не относится к профилю Doby"
            return
        }

        onScanCompleted()
        Task { @MainActor in
            openURL(url)
        }
    }
}

#Preview("QR-код") {
    @Previewable @State var showQRSheet = true

    ProfileQRScreen(
        showQRSheet: $showQRSheet,
        userUUID: PreviewFixtures.currentUserUUID,
        userImageURL: nil,
        onScanCompleted: {}
    )
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    @Previewable @State var showQRSheet = true

    ProfileQRScreen(
        showQRSheet: $showQRSheet,
        userUUID: PreviewFixtures.currentUserUUID,
        userImageURL: nil,
        onScanCompleted: {}
    )
    .PreviewAppEnvironment(theme: .dark)
}
