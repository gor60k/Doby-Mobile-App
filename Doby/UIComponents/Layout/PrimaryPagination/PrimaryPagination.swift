import SwiftUI

struct PrimaryPagination: View {
    @Environment(\.dsPalette) private var palette

    let numberOfPages: Int
    let currentPage: Int

    var body: some View {
        HStack(spacing: DSSpacing.xs) {
            ForEach(0..<max(numberOfPages, 0), id: \.self) { index in
                Capsule()
                    .fill(currentPage == index ? palette.primary : DSColors.indicatorInactive)
                    .frame(width: currentPage == index ? 20 : 8, height: 8)
                    .animation(DSMotion.standard, value: currentPage)
            }
        }
    }
}

#Preview {
    PrimaryPagination(numberOfPages: 4, currentPage: 1)
        .padding()
        .dsCanvasBackground()
        .PreviewAppEnvironment()
}
