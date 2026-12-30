import UIKit
import VisionKit

final class PrimaryScannerCoordinator: NSObject, DataScannerViewControllerDelegate {
    private let onScan: (String) -> Void
    private var hasScanned = false
    
    init(onScan: @escaping (String) -> Void) {
        self.onScan = onScan
    }
    
    func dataScanner(
        _ dataScanner: DataScannerViewController,
        didTapOn item: RecognizedItem
    ) {
        handle(item, scanner: dataScanner)
    }
    
    func dataScanner(
        _ dataScanner: DataScannerViewController,
        didAdd addedItems: [RecognizedItem],
        allItems: [RecognizedItem]
    ) {
        guard let item = addedItems.first else { return }
        handle(item, scanner: dataScanner)
    }
    
    private func handle(_ item: RecognizedItem, scanner: DataScannerViewController) {
        guard !hasScanned,
              case .barcode(let barcode) = item,
              let value = barcode.payloadStringValue
        else { return }
        
        hasScanned = true
        scanner.stopScanning()
        onScan(value)
    }
}
