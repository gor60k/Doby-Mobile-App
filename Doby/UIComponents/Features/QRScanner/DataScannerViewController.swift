import UIKit
import VisionKit
internal import Vision

extension DataScannerViewController {
    static func makeQRScanner(
        delegate: DataScannerViewControllerDelegate
    ) -> DataScannerViewController {
        let controller = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.qr])],
            qualityLevel: .balanced,
            recognizesMultipleItems: false,
            isHighFrameRateTrackingEnabled: true,
            isPinchToZoomEnabled: true,
            isGuidanceEnabled: true,
            isHighlightingEnabled: true
        )
        
        controller.delegate = delegate
        return controller
    }
}
