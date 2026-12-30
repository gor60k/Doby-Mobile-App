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

#Preview("Светлая", traits: .sizeThatFitsLayout) {
    WelcomeSlideContentView(
        slide: WelcomeSlide(
            id: 0,
            title: "Забота о питомце без тревоги",
            subtitle: "Проверенные догситтеры рядом — передержка, выгул и няня с фотоотчётами."
        )
    )
    .padding(DSSpacing.xl)
    .background(DSColors.bgSurface)
    .PreviewAppEnvironment(theme: .light)
}

#Preview("Тёмная", traits: .sizeThatFitsLayout) {
    WelcomeSlideContentView(
        slide: WelcomeSlide(
            id: 0,
            title: "Забота о питомце без тревоги",
            subtitle: "Проверенные догситтеры рядом — передержка, выгул и няня с фотоотчётами."
        )
    )
    .padding(DSSpacing.xl)
    .background(DSColors.bgSurface)
    .PreviewAppEnvironment(theme: .dark)
}
