import SwiftUI

struct PrimaryGalleryPagination: View {
    let currentPage: Int
    let itemsCount: Int

    var body: some View {
        Text("\(currentPage + 1) / \(itemsCount)")
            .dsTextStyle(.caption1, color: .white)
            .monospacedDigit()
            .padding(.horizontal, DSSpacing.sm)
            .padding(.vertical, DSSpacing.xxs)
            .background(Color.black.opacity(0.56), in: Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(0.16), lineWidth: 1)
            )
    }
}
