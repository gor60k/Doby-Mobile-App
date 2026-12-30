import SwiftUI
import UIKit
import Kingfisher

/// Нативная страница фото на базе `UIScrollView` (как в Telegram / Apple Photos):
/// сохраняет реальные пропорции фото (`scaleAspectFit`), плавный pinch-to-zoom (1x–4x),
/// double-tap зум в точку касания, инерция, состояние ошибки с повтором и передача горизонтальных свайпов пейджеру.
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
        doubleTap.delegate = context.coordinator
        scrollView.addGestureRecognizer(doubleTap)

        let singleTap = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleSingleTap)
        )
        singleTap.numberOfTapsRequired = 1
        singleTap.delegate = context.coordinator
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
    final class Coordinator: NSObject, UIScrollViewDelegate, UIGestureRecognizerDelegate {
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

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldReceive touch: UITouch
        ) -> Bool {
            !(touch.view is UIControl)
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
        view.contentMode = .scaleAspectFit
        view.clipsToBounds = true
        return view
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private let errorStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        stack.isHidden = true
        return stack
    }()

    private let errorIconView: UIImageView = {
        let image = UIImage(systemName: "photo.badge.exclamationmark")
        let view = UIImageView(image: image)
        view.tintColor = UIColor.white.withAlphaComponent(0.75)
        view.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 32, weight: .medium)
        return view
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.text = "Не удалось загрузить фото"
        label.textColor = UIColor.white.withAlphaComponent(0.85)
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textAlignment = .center
        return label
    }()

    private lazy var retryButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Повторить"
        config.baseBackgroundColor = UIColor.white.withAlphaComponent(0.18)
        config.baseForegroundColor = .white
        config.cornerStyle = .capsule
        config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 18, bottom: 10, trailing: 18)

        let button = UIButton(configuration: config)
        button.addTarget(self, action: #selector(handleRetryTap), for: .touchUpInside)
        return button
    }()

    private(set) var isAdjustingZoomProgrammatically = false
    private var currentURL: URL?
    private var lastLayoutSize: CGSize = .zero

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(imageView)
        addSubview(activityIndicator)

        errorStackView.addArrangedSubview(errorIconView)
        errorStackView.addArrangedSubview(errorLabel)
        errorStackView.addArrangedSubview(retryButton)
        addSubview(errorStackView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        activityIndicator.center = CGPoint(x: bounds.midX, y: bounds.midY)

        if !errorStackView.isHidden {
            let fittingSize = errorStackView.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
            errorStackView.bounds = CGRect(origin: .zero, size: fittingSize)
            errorStackView.center = CGPoint(x: bounds.midX, y: bounds.midY)
        }

        if bounds.size != lastLayoutSize, bounds.width > 0, bounds.height > 0 {
            lastLayoutSize = bounds.size
            updateImageFrame()
        }
    }

    func cancelLoading() {
        currentURL = nil
        imageView.kf.cancelDownloadTask()
        activityIndicator.stopAnimating()
        errorStackView.isHidden = true
    }

    func loadImage(url: URL?, forceReload: Bool = false) {
        guard forceReload || url != currentURL else { return }
        currentURL = url
        errorStackView.isHidden = true

        guard let url else {
            imageView.kf.cancelDownloadTask()
            imageView.image = nil
            activityIndicator.stopAnimating()
            return
        }

        activityIndicator.startAnimating()
        imageView.kf.setImage(
            with: url,
            options: [.transition(.fade(DSMotion.imageFadeDuration))]
        ) { [weak self] result in
            guard let self, self.currentURL == url else { return }
            switch result {
            case .success:
                self.activityIndicator.stopAnimating()
                self.errorStackView.isHidden = true
                self.resetZoomProgrammatically()
                self.updateImageFrame()
            case .failure(let error):
                guard !error.isTaskCancelled, !error.isNotCurrentTask else { return }
                self.activityIndicator.stopAnimating()
                self.imageView.image = nil
                self.errorStackView.isHidden = false
                self.setNeedsLayout()
            }
        }
    }

    @objc private func handleRetryTap() {
        guard let url = currentURL else { return }
        loadImage(url: url, forceReload: true)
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

        let targetSize: CGSize
        if let imageSize = imageView.image?.size, imageSize.width > 0, imageSize.height > 0 {
            let widthRatio = bounds.width / imageSize.width
            let heightRatio = bounds.height / imageSize.height
            let scale = min(widthRatio, heightRatio)
            targetSize = CGSize(
                width: floor(imageSize.width * scale),
                height: floor(imageSize.height * scale)
            )
        } else {
            let maxWidth = bounds.width
            let maxHeight = bounds.height * 0.78
            let desiredHeight = floor(maxWidth * 1.25)
            if desiredHeight <= maxHeight {
                targetSize = CGSize(width: floor(maxWidth), height: desiredHeight)
            } else {
                let height = floor(maxHeight)
                let width = floor(height * 0.8)
                targetSize = CGSize(width: width, height: height)
            }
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
