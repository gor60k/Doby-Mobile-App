import SwiftUI

struct ProfileQRImageView: View {
    let qrCodeImage: UIImage?

    var body: some View {
        VStack(spacing: DSSpacing.md) {
            Group {
                if let qrCodeImage {
                    Image(uiImage: qrCodeImage)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 212, height: 212)
                        .padding(DSSpacing.md)
                        .background(
                            RoundedRectangle.ds(DSRadius.sm)
                                .fill(Color.white)
                        )
                        .overlay(
                            RoundedRectangle.ds(DSRadius.sm)
                                .stroke(DSColors.borderHairline, lineWidth: 1)
                        )
                } else {
                    ProgressView()
                        .frame(width: 244, height: 244)
                }
            }

            VStack(spacing: DSSpacing.xxs) {
                Text("QR-код профиля")
                    .dsTextStyle(.title3, color: DSColors.textPrimary)

                Text("Отсканируйте, чтобы открыть профиль")
                    .dsTextStyle(.footnote, color: DSColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.top, 56)
        .padding(.horizontal, DSSpacing.xl)
        .padding(.bottom, DSSpacing.xl)
        .frame(maxWidth: .infinity)
        .dsCardSurface(radius: DSRadius.xl, hasShadow: true)
    }
}
