import SwiftUI

struct ProfileQRScreen: View {
    @Environment(PrimaryColorService.self) private var primaryColorService
    @Environment(\.openURL) private var openURL
    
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
    
    private var backgroundImageString: String {
        switch primaryColorService.primaryColor {
        case .yellow: return "QRScreenBackgroundYellow"
        case .blue: return "QRScreenBackgroundBlue"
        case .green: return "QRScreenBackgroundGreen"
        }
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
        VStack {
            VStack(spacing: 28) {
                ProfileQRAvatarView(avatarURL: viewModel?.avatarURL)

                ProfileQRImageView(qrCodeImage: qrCodeImage)
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)

            Spacer()
            
            ProfileQRBottomView(
                showQRSheet: $showQRSheet,
                showScanner: $showScanner,
                shareURL: viewModel?.shareURL
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(8)
        .padding(.bottom, 0)
        .background {
            Image(backgroundImageString)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
        .ignoresSafeArea(.container, edges: .bottom)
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
                    userImageURL: userImageURL,
                    primaryColor: primaryColorService.primaryColor.color
                )
            }
        }
    }

    private func handleScannedCode(_ code: String) {
        showScanner = false

        guard let url = URL(string: code.trimmingCharacters(in: .whitespacesAndNewlines)),
              DeepLinkManager.parse(url: url) != nil else {
            invalidQRMessage = "Отсканированный QR-код не является профилем Doby."
            return
        }

        onScanCompleted()
        Task { @MainActor in
            openURL(url)
        }
    }
}

#Preview {
    ProfileQRScreen(
        showQRSheet: .constant(true),
        userUUID: "1",
        userImageURL: "",
        onScanCompleted: {}
    )
    .PreviewAppEnvironment()
}
