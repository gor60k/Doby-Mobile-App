import Foundation

struct Photo: Codable, Hashable, Identifiable {
    let id: Int
    let imageURL: String
    let orderNumber: Int
    let isMain: Bool

    /// Вычисляет следующий доступный `orderNumber` в допустимом диапазоне API (`1...100`).
    nonisolated static func nextOrderNumber(for photos: [Photo]) -> Int {
        let maxOrder = photos.map(\.orderNumber).max() ?? 0
        if maxOrder < 100 {
            return max(1, maxOrder + 1)
        }
        let used = Set(photos.map(\.orderNumber))
        return (1...100).first(where: { !used.contains($0) }) ?? 100
    }
}
