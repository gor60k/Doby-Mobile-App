import SwiftUI
import UIKit
import Kingfisher

/// Нативная страница фото на базе `UIScrollView` (как в Telegram / Apple Photos):
/// единый портретный кадр 4:5 по ширине экрана (`scaleAspectFill`), плавный pinch-to-zoom (1x–4x),
/// double-tap зум в точку касания, инерция и бесшовная передача горизонтальных свайпов внешнему пейджеру.
struct ZoomablePhotoPageView: UIViewRepresentable {
    let url: URL?
    let isCurrentPage: Bool
    let onSingleTap: () -> Void
    let onZoomStateChanged: (Bool) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(
            onSingleTap: onSingleTap,
            onZoomStateChanged: onZoomStateChanged
        )
    }

    func makeUIView(context: Context) -> ZoomablePhotoScrollView {
        let scrollView = ZoomablePhotoScrollView()
        scrollView.delegate = context.coordinator
        scrollView.backgroundColor = .clear
        scrollView.minimumZoomScale = 1.0
        scrollView.maximumZoomScale = 4.0
        scrollView.bouncesZoom = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.decelerationRate = .fast
        scrollView.contentInsetAdjustmentBehavior = .never

        let doubleTap = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleDoubleTap(_:))
        )
        doubleTap.numberOfTapsRequired = 2
        scrollView.addGestureRecognizer(doubleTap)

        let singleTap = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleSingleTap)
        )
        singleTap.numberOfTapsRequired = 1
        singleTap.require(toFail: doubleTap)
        scrollView.addGestureRecognizer(singleTap)

        context.coordinator.scrollView = scrollView
        scrollView.loadImage(url: url)

        return scrollView
    }

    func updateUIView(_ scrollView: ZoomablePhotoScrollView, context: Context) {
        context.coordinator.onSingleTap = onSingleTap
        context.coordinator.onZoomStateChanged = onZoomStateChanged

        scrollView.loadImage(url: url)

        if !isCurrentPage, scrollView.zoomScale > 1.01 {
            context.coordinator.resetZoomReport()
            scrollView.resetZoomProgrammatically()
        }
    }

    static func dismantleUIView(_ uiView: ZoomablePhotoScrollView, coordinator: Coordinator) {
        uiView.cancelLoading()
    }

    // MARK: - Coordinator

    @MainActor
    final class Coordinator: NSObject, UIScrollViewDelegate {
        var onSingleTap: () -> Void
        var onZoomStateChanged: (Bool) -> Void
        weak var scrollView: ZoomablePhotoScrollView?
        private var lastReportedZoomed = false

        init(
            onSingleTap: @escaping () -> Void,
            onZoomStateChanged: @escaping (Bool) -> Void
        ) {
            self.onSingleTap = onSingleTap
            self.onZoomStateChanged = onZoomStateChanged
        }

        func resetZoomReport() {
            lastReportedZoomed = false
        }

        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            (scrollView as? ZoomablePhotoScrollView)?.imageView
        }

        func scrollViewDidZoom(_ scrollView: UIScrollView) {
            guard let photoScrollView = scrollView as? ZoomablePhotoScrollView else { return }
            photoScrollView.centerImage()
            guard !photoScrollView.isAdjustingZoomProgrammatically else { return }
            reportZoomState(scrollView.zoomScale > 1.01)
        }

        func scrollViewDidEndZooming(
            _ scrollView: UIScrollView,
            with view: UIView?,
            atScale scale: CGFloat
        ) {
            guard let photoScrollView = scrollView as? ZoomablePhotoScrollView else { return }
            photoScrollView.centerImage()
            guard !photoScrollView.isAdjustingZoomProgrammatically else { return }
            reportZoomState(scale > 1.01)
        }

        @objc func handleSingleTap() {
            onSingleTap()
        }

        @objc func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
            guard let scrollView, scrollView.imageView.image != nil else { return }

            if scrollView.zoomScale > 1.01 {
                scrollView.setZoomScale(1.0, animated: true)
            } else {
                let point = gesture.location(in: scrollView.imageView)
                let targetScale: CGFloat = 2.5
                let width = scrollView.bounds.width / targetScale
                let height = scrollView.bounds.height / targetScale
                let zoomRect = CGRect(
                    x: point.x - width / 2,
                    y: point.y - height / 2,
                    width: width,
                    height: height
                )
                scrollView.zoom(to: zoomRect, animated: true)
            }
        }

        private func reportZoomState(_ isZoomed: Bool) {
            guard isZoomed != lastReportedZoomed else { return }
            lastReportedZoomed = isZoomed
            onZoomStateChanged(isZoomed)
        }
    }
}

// MARK: - ZoomablePhotoScrollView

final class ZoomablePhotoScrollView: UIScrollView {
    let imageView: UIImageView = {
        let view = UIImageView()
        view.contentMode = .scaleAspectFill
        view.clipsToBounds = true
        return view
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private(set) var isAdjustingZoomProgrammatically = false
    private var currentURL: URL?
    private var lastLayoutSize: CGSize = .zero

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(imageView)
        addSubview(activityIndicator)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        activityIndicator.center = CGPoint(x: bounds.midX, y: bounds.midY)

        if bounds.size != lastLayoutSize, bounds.width > 0, bounds.height > 0 {
            lastLayoutSize = bounds.size
            updateImageFrame()
        }
    }

    func cancelLoading() {
        currentURL = nil
        imageView.kf.cancelDownloadTask()
        activityIndicator.stopAnimating()
    }

    func loadImage(url: URL?) {
        guard url != currentURL else { return }
        currentURL = url

        guard let url else {
            imageView.kf.cancelDownloadTask()
            imageView.image = nil
            activityIndicator.stopAnimating()
            return
        }

        activityIndicator.startAnimating()
        imageView.kf.setImage(
            with: url,
            options: [.transition(.fade(0.18))]
        ) { [weak self] _ in
            guard let self, self.currentURL == url else { return }
            self.activityIndicator.stopAnimating()
            self.resetZoomProgrammatically()
            self.updateImageFrame()
        }
    }

    func resetZoomProgrammatically() {
        isAdjustingZoomProgrammatically = true
        defer { isAdjustingZoomProgrammatically = false }

        if zoomScale != 1.0 {
            setZoomScale(1.0, animated: false)
        }
        centerImage()
        contentOffset = CGPoint(x: -contentInset.left, y: -contentInset.top)
    }

    func updateImageFrame() {
        guard bounds.width > 0, bounds.height > 0 else { return }

        let maxWidth = bounds.width
        let maxHeight = bounds.height * 0.78
        let desiredHeight = floor(maxWidth * 1.25)

        let targetSize: CGSize
        if desiredHeight <= maxHeight {
            targetSize = CGSize(width: floor(maxWidth), height: desiredHeight)
        } else {
            let height = floor(maxHeight)
            let width = floor(height * 0.8)
            targetSize = CGSize(width: width, height: height)
        }

        isAdjustingZoomProgrammatically = true
        defer { isAdjustingZoomProgrammatically = false }

        let currentScale = zoomScale
        if currentScale != 1.0 {
            zoomScale = 1.0
        }

        imageView.frame = CGRect(origin: .zero, size: targetSize)
        contentSize = targetSize

        if currentScale != 1.0 {
            zoomScale = currentScale
        }

        centerImage()

        if zoomScale <= 1.01 {
            contentOffset = CGPoint(x: -contentInset.left, y: -contentInset.top)
        }
    }

    func centerImage() {
        let horizontalInset = floor(max((bounds.width - contentSize.width) * 0.5, 0))
        let verticalInset = floor(max((bounds.height - contentSize.height) * 0.5, 0))
        contentInset = UIEdgeInsets(
            top: verticalInset,
            left: horizontalInset,
            bottom: verticalInset,
            right: horizontalInset
        )
    }
}
