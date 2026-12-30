import SwiftUI

struct ProfileQRBottomView: View {
    @Environment(\.dsPalette) private var palette

    @Binding var showScanner: Bool
    let shareURL: URL?

    var body: some View {
        VStack(spacing: DSSpacing.sm) {
            if let shareURL {
                ShareLink(item: shareURL) {
                    Label("Поделиться", systemImage: "square.and.arrow.up")
                        .dsTextStyle(.headline, color: palette.onPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: DSSpacing.primaryButtonHeight)
                        .background(
                            RoundedRectangle.ds(DSRadius.md)
                                .fill(palette.primary)
                        )
                }
                .buttonStyle(.plain)
            }

            Button {
                showScanner = true
            } label: {
                Label("Сканировать QR-код", systemImage: "qrcode.viewfinder")
                    .dsTextStyle(.headline, color: DSColors.textPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: DSSpacing.primaryButtonHeight)
                    .background(
                        RoundedRectangle.ds(DSRadius.md)
                            .fill(DSColors.bgSurface)
                    )
                    .overlay(
                        RoundedRectangle.ds(DSRadius.md)
                            .stroke(DSColors.borderHairline, lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, DSSpacing.xl)
        .padding(.bottom, DSSpacing.lg)
    }
}
