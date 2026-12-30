import SwiftUI
import QRCode
import Observation

@MainActor
@Observable
final class ProfileQRViewModel {
    let userUUID: String
    let userImageURL: String?

    let profileURLString: String
    let qrImage: UIImage?

    var shareURL: URL? {
        URL(string: profileURLString)
    }

    var avatarURL: URL? {
        guard let userImageURL, !userImageURL.isEmpty else { return nil }

        return APIConstants
            .getImageBaseURL()
            .appendingPathComponent(userImageURL)
    }

    init(
        userUUID: String,
        userImageURL: String?
    ) {
        self.userUUID = userUUID
        self.userImageURL = userImageURL
        self.profileURLString = "dobydog://profile/\(userUUID)"
        self.qrImage = Self.generateQRImage(for: "dobydog://profile/\(userUUID)")
    }

    private static func generateQRImage(for urlString: String) -> UIImage? {
        guard let doc = try? QRCode.Document(utf8String: urlString) else {
            return nil
        }

        // Высококонтрастный графит #111114 на белом для мгновенного сканирования
        let darkInk = UIColor(red: 17.0 / 255.0, green: 17.0 / 255.0, blue: 20.0 / 255.0, alpha: 1.0)
        doc.design.backgroundColor(UIColor.white.cgColor)
        doc.design.foregroundColor(darkInk.cgColor)

        doc.design.shape.onPixels = QRCode.PixelShape.RoundedPath()
        doc.design.shape.eye = QRCode.EyeShape.RoundedRect()
        doc.design.shape.pupil = QRCode.PupilShape.RoundedRect()

        doc.errorCorrection = .high

        if let logo = UIImage(named: "QRLogo"),
           let cgLogo = Self.makeSquircleLogo(from: logo) {
            doc.logoTemplate = QRCode.LogoTemplate(
                image: cgLogo,
                path: CGPath(
                    roundedRect: CGRect(
                        x: 0.37,
                        y: 0.37,
                        width: 0.26,
                        height: 0.26
                    ),
                    cornerWidth: 0.06,
                    cornerHeight: 0.06,
                    transform: nil
                ),
                inset: 0.08
            )
        }

        guard let cgImage = try? doc.cgImage(dimension: 800) else {
            return nil
        }

        return UIImage(cgImage: cgImage)
    }

    private static func makeSquircleLogo(from image: UIImage, size: CGFloat = 256) -> CGImage? {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false

        let rect = CGRect(origin: .zero, size: CGSize(width: size, height: size))
        let renderer = UIGraphicsImageRenderer(size: rect.size, format: format)
        let rounded = renderer.image { _ in
            UIBezierPath(roundedRect: rect, cornerRadius: size * 0.225).addClip()
            image.draw(in: rect)
        }
        return rounded.cgImage
    }
}
