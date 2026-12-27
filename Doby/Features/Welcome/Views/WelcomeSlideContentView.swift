import SwiftUI

struct WelcomeSlideContentView: View {
    let slide: WelcomeSlide

    var body: some View {
        VStack(spacing: DSSpacing.sm) {
            Text(slide.title)
                .dsTextStyle(.display, color: DSColors.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text(slide.subtitle)
                .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .padding(.horizontal, DSSpacing.xxs)
    }
}
