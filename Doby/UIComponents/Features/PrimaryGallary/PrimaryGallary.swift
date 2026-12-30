import SwiftUI

struct PrimaryGallary: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let fullName: String
    let photos: [Photo]
    let initialPage: Int
    let usesZoomTransition: Bool
    let hidePhotoGallary: () -> Void

    @State private var currentPage: Int
    @State private var isChromeVisible = true
    @State private var isZoomed = false
    @State private var dismissOffset: CGFloat = 0
    @State private var isDraggingToDismiss = false
    @State private var isDismissing = false
    @GestureState private var isDismissDragActive = false

    private let baseURL = APIConstants.getImageBaseURL()

    init(
        fullName: String,
        photos: [Photo],
        initialPage: Int = 0,
        usesZoomTransition: Bool = false,
        hidePhotoGallary: @escaping () -> Void
    ) {
        self.fullName = fullName
        self.photos = photos
        self.initialPage = initialPage
        self.usesZoomTransition = usesZoomTransition
        self.hidePhotoGallary = hidePhotoGallary
        let clamped = photos.isEmpty ? 0 : min(max(initialPage, 0), photos.count - 1)
        _currentPage = State(initialValue: clamped)
    }

    private func photoURL(for imageURL: String) -> URL? {
        let trimmed = imageURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return baseURL.appendingPathComponent(trimmed)
    }

    private var backdropOpacity: Double {
        let progress = min(abs(dismissOffset) / 280.0, 1.0)
        return max(0.0, 1.0 - progress)
    }

    private var dragScale: CGFloat {
        guard !reduceMotion else { return 1.0 }
        let progress = min(abs(dismissOffset) / 600.0, 0.12)
        return 1.0 - progress
    }

    private var trimmedName: String {
        fullName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        ZStack {
            Color.black
                .opacity(backdropOpacity)
                .ignoresSafeArea()

            if photos.isEmpty {
                ContentUnavailableView(
                    "Нет фотографий",
                    systemImage: "photo.on.rectangle.angled"
                )
                .foregroundStyle(.white)
            } else {
                TabView(selection: $currentPage) {
                    ForEach(Array(photos.enumerated()), id: \.element.id) { index, photo in
                        ZoomablePhotoPageView(
                            url: photoURL(for: photo.imageURL),
                            isCurrentPage: index == currentPage,
                            onSingleTap: {
                                DSMotion.withMotion(DSMotion.fast, reduceMotion: reduceMotion) {
                                    isChromeVisible.toggle()
                                }
                            },
                            onZoomStateChanged: { zoomed in
                                if index == currentPage {
                                    isZoomed = zoomed
                                }
                            }
                        )
                        .ignoresSafeArea()
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .ignoresSafeArea()
                .offset(y: dismissOffset)
                .scaleEffect(dragScale)
                .simultaneousGesture(dismissGesture, isEnabled: !isZoomed && !usesZoomTransition)
                .onChange(of: currentPage) { _, _ in
                    isZoomed = false
                }
                .onChange(of: photos.count) { _, newCount in
                    if newCount == 0 {
                        currentPage = 0
                    } else if currentPage >= newCount {
                        currentPage = newCount - 1
                    }
                }
                .onChange(of: isDismissDragActive) { _, isActive in
                    if !isActive, !isDismissing, isDraggingToDismiss || dismissOffset != 0 {
                        resetDismissDrag()
                    }
                }
                .onChange(of: isZoomed) { _, zoomed in
                    if zoomed, !isDismissing, isDraggingToDismiss || dismissOffset != 0 {
                        resetDismissDrag()
                    }
                }
            }
        }
        .overlay(alignment: .top) {
            if isChromeVisible && !isDraggingToDismiss {
                topBar
                    .transition(.opacity)
            }
        }
        .animation(
            DSMotion.resolved(DSMotion.fast, reduceMotion: reduceMotion),
            value: isDraggingToDismiss
        )
        .sensoryFeedback(.selection, trigger: currentPage)
        .statusBarHidden(!isChromeVisible)
    }

    // MARK: - Top Bar

    private var topBar: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.black.opacity(0.62),
                    Color.black.opacity(0.24),
                    Color.clear
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .top)

            HStack(spacing: DSSpacing.sm) {
                Button(action: hidePhotoGallary) {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(.white.opacity(0.16), in: Circle())
                        .frame(width: DSSpacing.minTouchTarget, height: DSSpacing.minTouchTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.dsPressScale)
                .accessibilityLabel("Закрыть галерею")

                VStack(spacing: 2) {
                    if photos.count > 1 {
                        Text("\(min(currentPage + 1, photos.count)) из \(photos.count)")
                            .dsTextStyle(.headline, color: .white)
                            .monospacedDigit()
                            .contentTransition(.numericText())

                        if !trimmedName.isEmpty {
                            Text(trimmedName)
                                .dsTextStyle(.caption1, color: .white.opacity(0.75))
                                .lineLimit(1)
                        }
                    } else if !trimmedName.isEmpty {
                        Text(trimmedName)
                            .dsTextStyle(.headline, color: .white)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity)

                Color.clear
                    .frame(width: DSSpacing.minTouchTarget, height: DSSpacing.minTouchTarget)
            }
            .padding(.horizontal, DSSpacing.sm)
            .padding(.top, DSSpacing.xs)
            .padding(.bottom, DSSpacing.sm)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Swipe-to-Dismiss

    private var dismissGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .updating($isDismissDragActive) { _, state, _ in
                state = true
            }
            .onChanged { value in
                guard !isDismissing else { return }
                let dx = abs(value.translation.width)
                let dy = value.translation.height

                if !isDraggingToDismiss {
                    guard dy > 10, dy > dx * 1.35 else { return }
                    DSMotion.withMotion(DSMotion.fast, reduceMotion: reduceMotion) {
                        isDraggingToDismiss = true
                    }
                }

                dismissOffset = max(0, dy)
            }
            .onEnded { value in
                guard isDraggingToDismiss, !isDismissing else { return }

                let shouldDismiss = value.translation.height > 110
                    || value.predictedEndTranslation.height > 260

                if shouldDismiss {
                    isDismissing = true
                    if reduceMotion || usesZoomTransition {
                        hidePhotoGallary()
                    } else {
                        withAnimation(DSMotion.fast) {
                            dismissOffset = 420
                        } completion: {
                            hidePhotoGallary()
                        }
                    }
                } else {
                    resetDismissDrag()
                }
            }
    }

    private func resetDismissDrag() {
        DSMotion.withMotion(DSMotion.standard, reduceMotion: reduceMotion) {
            dismissOffset = 0
            isDraggingToDismiss = false
        }
    }
}

#Preview("Пустая") {
    PrimaryGallary(
        fullName: PreviewFixtures.currentUser.username,
        photos: [],
        hidePhotoGallary: {}
    )
    .PreviewAppEnvironment()
}

#Preview("С пагинацией") {
    PrimaryGallary(
        fullName: "Анна Смирнова",
        photos: [
            Photo(id: 1, imageURL: "", orderNumber: 1, isMain: true),
            Photo(id: 2, imageURL: "", orderNumber: 2, isMain: false),
            Photo(id: 3, imageURL: "", orderNumber: 3, isMain: false)
        ],
        initialPage: 1,
        hidePhotoGallary: {}
    )
    .PreviewAppEnvironment()
}
