import SwiftUI

struct WelcomeScreen: View {
    @Environment(AppContainer.self) private var appContainer
    @Environment(\.dsPalette) private var palette

    private var sessionService: SessionService { appContainer.sessionService }

    @State private var viewModel = WelcomeViewModel()

    var body: some View {
        ZStack(alignment: .bottom) {
            // MARK: - Студийная верхняя зона с изображением
            ZStack {
                palette.studio

                Image("welcomeImage")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .containerRelativeFrame(.horizontal)
                    .clipped()
            }
            .ignoresSafeArea()

            // MARK: - Прижатый нижний лист (r=[28, 28, 0, 0])
            VStack(spacing: DSSpacing.lg) {
                PrimaryPagination(
                    numberOfPages: viewModel.slides.count,
                    currentPage: viewModel.currentPage
                )

                PrimarySlider(
                    currentPage: $viewModel.currentPage,
                    items: viewModel.slides
                ) { slide in
                    WelcomeSlideContentView(slide: slide)
                }

                VStack(spacing: DSSpacing.sm) {
                    PrimaryButton(
                        title: viewModel.isLastSlide ? "Продолжить" : "Далее",
                        action: {
                            if viewModel.isLastSlide {
                                sessionService.setRegistered(true)
                            } else {
                                withAnimation(DSMotion.standard) {
                                    viewModel.currentPage += 1
                                }
                            }
                        }
                    )

                    Button {
                        sessionService.setRegistered(true)
                    } label: {
                        HStack(spacing: DSSpacing.xxs) {
                            Text("Уже есть аккаунт ·")
                                .dsTextStyle(.footnote, color: DSColors.textSecondary)
                            Text("Войти")
                                .dsTextStyle(.footnote, color: palette.ink)
                        }
                        .frame(minHeight: DSSpacing.minTouchTarget)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, DSSpacing.xl)
            .padding(.horizontal, DSSpacing.xl)
            .padding(.bottom, DSSpacing.sm)
            .frame(maxWidth: .infinity)
            .background {
                UnevenRoundedRectangle.dsSheet(DSRadius.sheet)
                    .fill(DSColors.bgSurface)
                    .ignoresSafeArea(edges: .bottom)
            }
        }
        .overlay(alignment: .topTrailing) {
            if !viewModel.isLastSlide {
                UtilityButton(
                    action: { sessionService.setRegistered(true) },
                    title: "Пропустить",
                    variant: .frosted
                )
                .padding(.top, DSSpacing.sm)
                .padding(.trailing, DSSpacing.xl)
            }
        }
    }
}

#Preview {
    WelcomeScreen()
        .PreviewAppEnvironment()
}
