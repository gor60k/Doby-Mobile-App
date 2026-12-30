import SwiftUI
import Kingfisher

/// Обёртка над `KFImage` с единым fade-in (с учётом `Reduce Motion`), отменой при исчезновении и fallback при ошибке загрузки.
struct DSRemoteImage<Placeholder: View, Fallback: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let url: URL?
    let contentMode: SwiftUI.ContentMode
    @ViewBuilder let placeholder: () -> Placeholder
    @ViewBuilder let fallback: () -> Fallback

    @State private var failedURL: URL?

    init(
        url: URL?,
        contentMode: SwiftUI.ContentMode = .fill,
        @ViewBuilder placeholder: @escaping () -> Placeholder,
        @ViewBuilder fallback: @escaping () -> Fallback
    ) {
        self.url = url
        self.contentMode = contentMode
        self.placeholder = placeholder
        self.fallback = fallback
    }

    var body: some View {
        if let url, failedURL != url {
            KFImage(url)
                .placeholder {
                    placeholder()
                }
                .onFailure { error in
                    guard !error.isTaskCancelled, !error.isNotCurrentTask else { return }
                    failedURL = url
                }
                .onSuccess { _ in
                    if failedURL == url {
                        failedURL = nil
                    }
                }
                .fade(duration: reduceMotion ? 0 : DSMotion.imageFadeDuration)
                .cancelOnDisappear(true)
                .resizable()
                .aspectRatio(contentMode: contentMode)
        } else {
            fallback()
        }
    }
}
