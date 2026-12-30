import SwiftUI

enum ProfileGalleryPhotos {
    /// Фильтрует пустые URL и ставит главное фото (`isMain`) первым, сохраняя порядок остальных.
    static func ordered(from photos: [Photo]) -> [Photo] {
        let valid = photos.filter { !$0.imageURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        guard let mainIndex = valid.firstIndex(where: \.isMain), mainIndex > 0 else {
            return valid
        }
        var reordered = valid
        let mainPhoto = reordered.remove(at: mainIndex)
        reordered.insert(mainPhoto, at: 0)
        return reordered
    }
}

/// Инлайн-галерея шапки профиля:
/// честный `aspectFill` без искажения ширины, перелистывание свайпом и тапом по левому/правому краю,
/// открытие fullscreen по тапу в центр, компактная пагинация `1 / n` в нижнем левом углу.
struct ProfileHeroGalleryView<Placeholder: View>: View {
    @Environment(\.dsPalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Binding var currentPage: Int
    let photos: [Photo]
    let height: CGFloat
    let onOpenGallery: (Int) -> Void
    @ViewBuilder let placeholder: () -> Placeholder

    @State private var pageChangeTapCount = 0

    private let baseURL = APIConstants.getImageBaseURL()

    private var orderedPhotos: [Photo] {
        ProfileGalleryPhotos.ordered(from: photos)
    }

    private func fullImageURL(for imageURL: String) -> URL? {
        let trimmed = imageURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return baseURL.appendingPathComponent(trimmed)
    }

    private var isPreview: Bool {
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }

    var body: some View {
        ZStack {
            palette.studio

            if orderedPhotos.isEmpty {
                Color.clear
                    .frame(maxWidth: .infinity)
                    .frame(height: height)
                    .overlay {
                        placeholder()
                    }
                    .clipped()
            } else {
                GeometryReader { proxy in
                    TabView(selection: $currentPage) {
                        ForEach(Array(orderedPhotos.enumerated()), id: \.element.id) { index, photo in
                            slideView(for: photo)
                                .tag(index)
                                .contentShape(Rectangle())
                                .onTapGesture(coordinateSpace: .local) { location in
                                    handleTap(at: location, width: proxy.size.width)
                                }
                                .accessibilityAddTraits(.isButton)
                                .accessibilityLabel(
                                    orderedPhotos.count > 1
                                        ? "Фото \(index + 1) из \(orderedPhotos.count). Нажмите, чтобы открыть галерею"
                                        : "Открыть галерею фото"
                                )
                                .accessibilityAdjustableAction { direction in
                                    switch direction {
                                    case .increment:
                                        if currentPage < orderedPhotos.count - 1 {
                                            DSMotion.withMotion(DSMotion.fast, reduceMotion: reduceMotion) {
                                                currentPage += 1
                                            }
                                        }
                                    case .decrement:
                                        if currentPage > 0 {
                                            DSMotion.withMotion(DSMotion.fast, reduceMotion: reduceMotion) {
                                                currentPage -= 1
                                            }
                                        }
                                    @unknown default:
                                        break
                                    }
                                }
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .frame(width: proxy.size.width, height: height)
                }
                .frame(height: height)
            }
        }
        .frame(height: height)
        .clipped()
        .overlay(alignment: .bottomLeading) {
            if orderedPhotos.count > 1 {
                PrimaryGalleryPagination(
                    currentPage: min(currentPage, orderedPhotos.count - 1),
                    itemsCount: orderedPhotos.count
                )
                .padding(.leading, DSSpacing.screenHorizontal)
                .padding(.bottom, DSSpacing.xxxl)
                .allowsHitTesting(false)
            }
        }
        .onChange(of: orderedPhotos.count) { _, newCount in
            if newCount == 0 {
                currentPage = 0
            } else if currentPage >= newCount {
                currentPage = newCount - 1
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: pageChangeTapCount)
    }

    // MARK: - Slide

    private func slideView(for photo: Photo) -> some View {
        Color.clear
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay {
                if isPreview {
                    placeholder()
                } else {
                    DSRemoteImage(url: fullImageURL(for: photo.imageURL)) {
                        ZStack {
                            palette.studio
                            ProgressView()
                                .tint(palette.onPrimary)
                        }
                    } fallback: {
                        placeholder()
                    }
                }
            }
            .clipped()
    }

    // MARK: - Tap Handling

    private func handleTap(at location: CGPoint, width: CGFloat) {
        let count = orderedPhotos.count
        guard count > 0 else { return }

        guard count > 1, width > 0 else {
            onOpenGallery(0)
            return
        }

        let leftBoundary = width * 0.28
        let rightBoundary = width * 0.72

        if location.x < leftBoundary {
            if currentPage > 0 {
                pageChangeTapCount += 1
                DSMotion.withMotion(DSMotion.fast, reduceMotion: reduceMotion) {
                    currentPage -= 1
                }
            }
        } else if location.x > rightBoundary {
            if currentPage < count - 1 {
                pageChangeTapCount += 1
                DSMotion.withMotion(DSMotion.fast, reduceMotion: reduceMotion) {
                    currentPage += 1
                }
            }
        } else {
            onOpenGallery(min(currentPage, count - 1))
        }
    }
}
