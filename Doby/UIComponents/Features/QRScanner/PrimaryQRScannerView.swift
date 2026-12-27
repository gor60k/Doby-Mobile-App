import SwiftUI
import UIKit
import VisionKit

struct PrimaryQRScannerView: View {
    let onScan: (String) -> Void
    let onClose: () -> Void

    private var isScannerAvailable: Bool {
        DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            if isScannerAvailable {
                QRDataScannerRepresentable(onScan: onScan)
                    .ignoresSafeArea()
            } else {
                ContentUnavailableView(
                    "Сканер QR недоступен",
                    systemImage: "camera.viewfinder",
                    description: Text("Разрешите доступ к камере в настройках устройства или используйте устройство с камерой.")
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .dsCanvasBackground()
            }

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(.black.opacity(0.6), in: Circle())
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Закрыть сканер")
            .padding(.top, DSSpacing.xs)
            .padding(.trailing, DSSpacing.sm)
        }
    }
}

private struct QRDataScannerRepresentable: UIViewControllerRepresentable {
    let onScan: (String) -> Void

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let controller = DataScannerViewController.makeQRScanner(
            delegate: context.coordinator
        )
        try? controller.startScanning()
        return controller
    }

    func updateUIViewController(_ uiViewController: DataScannerViewController, context: Context) {}

    static func dismantleUIViewController(_ uiViewController: DataScannerViewController, coordinator: PrimaryScannerCoordinator) {
        uiViewController.stopScanning()
    }

    func makeCoordinator() -> PrimaryScannerCoordinator {
        PrimaryScannerCoordinator(onScan: onScan)
    }
}

#Preview("Сканер QR") {
    PrimaryQRScannerView(
        onScan: { _ in },
        onClose: {}
    )
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    PrimaryQRScannerView(
        onScan: { _ in },
        onClose: {}
    )
    .PreviewAppEnvironment(theme: .dark)
}
