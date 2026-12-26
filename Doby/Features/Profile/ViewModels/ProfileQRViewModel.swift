import SwiftUI
import QRCode
import Observation

@MainActor
@Observable
final class ProfileQRViewModel {
    let userUUID: String
    let userImageURL: String?
    
    let profileURLString: String
    let primaryColor: Color
    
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
        userImageURL: String?,
        primaryColor: Color
    ) {
        self.userUUID = userUUID
        self.userImageURL = userImageURL
        self.profileURLString = "dobydog://profile/\(userUUID)"
        self.primaryColor = primaryColor
        self.qrImage = Self.generateQRImage(
            for: "dobydog://profile/\(userUUID)",
            primaryColor: primaryColor
        )
    }
    
    private static func generateQRImage(
        for urlString: String,
        primaryColor: Color
    ) -> UIImage? {
        guard let doc = try? QRCode.Document(utf8String: urlString) else {
            return nil
        }

        doc.design.backgroundColor(UIColor.white.cgColor)
        doc.design.foregroundColor(UIColor(primaryColor).cgColor)

        doc.design.shape.onPixels = QRCode.PixelShape.RoundedPath()
        doc.design.shape.eye = QRCode.EyeShape.RoundedRect()
        doc.design.shape.pupil = QRCode.PupilShape.RoundedRect()
        
        doc.errorCorrection = .high

        if let logo = UIImage(named: "MockLogo"),
           let cgLogo = logo.cgImage {
            doc.logoTemplate = QRCode.LogoTemplate(
                image: cgLogo,
                path: CGPath(
                    roundedRect: CGRect(
                        x: 0.37,
                        y: 0.37,
                        width: 0.26,
                        height: 0.26
                    ),
                    cornerWidth: 0.08,
                    cornerHeight: 0.08,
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
}
