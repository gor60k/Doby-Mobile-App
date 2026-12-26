import SwiftUI

struct WelcomeScreen: View {
    @Environment(AppContainer.self) private var appContainer
    
    private var sessionService: SessionService { appContainer.sessionService }
    
    @State private var viewModel = WelcomeViewModel()
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // MARK: - фоновое изображение
            Image("welcomeImage")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .containerRelativeFrame(.horizontal)
                .clipped()
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                // MARK: - Пагинация для слайдера
                PrimaryPagination(
                    numberOfPages: viewModel.slides.count,
                    currentPage: viewModel.currentPage
                )
                
                // MARK: - Сам слайдер
                PrimarySlider(
                    currentPage: $viewModel.currentPage,
                    items: viewModel.slides
                ) { slide in
                    WelcomeSlideContentView(slide: slide)
                }
                
                // MARK: - Кнопка перехода к следующему слайду или входу
                PrimaryButton(
                    title: viewModel.isLastSlide ? "Продолжить" : "Далее",
                    action: {
                        if viewModel.isLastSlide {
                            sessionService.setRegistered(true)
                        } else {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                viewModel.currentPage += 1
                            }
                        }
                    }
                )
            }
            .padding(EdgeInsets(top: 16, leading: 16, bottom: 20, trailing: 16))
            .background(.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
        }
        .overlay(alignment: .topTrailing) {
            if !viewModel.isLastSlide {
                Button("Пропустить") {
                    sessionService.setRegistered(true)
                }
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(.top, 12)
                .padding(.trailing, 16)
            }
        }
    }
}

#Preview {
    WelcomeScreen()
        .PreviewAppEnvironment()
}
