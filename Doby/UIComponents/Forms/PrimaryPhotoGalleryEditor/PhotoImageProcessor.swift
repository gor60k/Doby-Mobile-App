import Foundation
import PhotosUI
import SwiftUI
import UIKit

/// Результат сжатия выбранного пользователем изображения для загрузки и превью.
struct ProcessedPhoto: Identifiable {
    let id: UUID
    let data: Data
    let image: UIImage

    init(id: UUID = UUID(), data: Data, image: UIImage) {
        self.id = id
        self.data = data
        self.image = image
    }
}

/// Утилита масштабирования и JPEG-сжатия изображений вне `MainActor`.
enum PhotoImageProcessor {
    nonisolated static let defaultMaxDimension: CGFloat = 1200
    nonisolated static let defaultCompressionQuality: CGFloat = 0.65

    nonisolated static func compressImageData(
        _ rawData: Data,
        maxDimension: CGFloat = defaultMaxDimension,
        compressionQuality: CGFloat = defaultCompressionQuality
    ) -> Data? {
        guard let image = UIImage(data: rawData) else { return nil }
        let originalSize = image.size
        guard originalSize.width > 0, originalSize.height > 0 else { return nil }

        let scale = min(
            maxDimension / originalSize.width,
            maxDimension / originalSize.height,
            1
        )
        let targetSize = CGSize(
            width: max(1, floor(originalSize.width * scale)),
            height: max(1, floor(originalSize.height * scale))
        )

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }

        return resized.jpegData(compressionQuality: compressionQuality)
    }

    static func loadAndProcess(
        _ items: [PhotosPickerItem],
        maxDimension: CGFloat = defaultMaxDimension,
        compressionQuality: CGFloat = defaultCompressionQuality
    ) async -> [ProcessedPhoto] {
        var result: [ProcessedPhoto] = []

        for item in items {
            if Task.isCancelled { break }
            guard let rawData = try? await item.loadTransferable(type: Data.self) else {
                continue
            }
            if Task.isCancelled { break }

            let compressedData = await Task.detached(priority: .userInitiated) {
                compressImageData(
                    rawData,
                    maxDimension: maxDimension,
                    compressionQuality: compressionQuality
                )
            }.value

            if Task.isCancelled { break }
            guard let compressedData, let previewImage = UIImage(data: compressedData) else {
                continue
            }

            result.append(ProcessedPhoto(data: compressedData, image: previewImage))
        }

        return result
    }
}
