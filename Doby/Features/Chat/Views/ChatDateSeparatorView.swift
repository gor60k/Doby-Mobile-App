import SwiftUI

struct ChatDateSeparatorView: View {
    let title: String

    var body: some View {
        Text(title)
            .dsTextStyle(.caption1, color: DSColors.textSecondary)
            .monospacedDigit()
            .padding(.horizontal, DSSpacing.sm)
            .padding(.vertical, DSSpacing.xxs)
            .background(
                Capsule()
                    .fill(DSColors.bgGrouped)
            )
            .overlay(
                Capsule()
                    .stroke(DSColors.borderHairline, lineWidth: 1)
            )
            .frame(maxWidth: .infinity)
            .padding(.top, DSSpacing.md)
            .padding(.bottom, DSSpacing.xs)
            .accessibilityAddTraits(.isHeader)
    }
}

#Preview {
    VStack(spacing: 0) {
        ChatDateSeparatorView(title: "Вчера")
        ChatDateSeparatorView(title: "Сегодня")
    }
    .padding()
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
