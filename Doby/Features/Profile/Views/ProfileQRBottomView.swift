import SwiftUI

struct ProfileQRBottomView: View {
    @Environment(\.dsPalette) private var palette

    @Binding var showScanner: Bool
    let shareURL: URL?

    var body: some View {
        VStack(spacing: DSSpacing.sm) {
            if let shareURL {
                ShareLink(item: shareURL) {
                    HStack(spacing: DSSpacing.xs) {
                        DSIconView(.actionShare, size: 22)
                        Text("Поделиться")
                    }
                    .dsTextStyle(.headline, color: palette.onPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: DSSpacing.primaryButtonHeight)
                    .background(
                        RoundedRectangle.ds(DSRadius.md)
                            .fill(palette.primary)
                    )
                    .contentShape(RoundedRectangle.ds(DSRadius.md))
                }
                .buttonStyle(.dsPressScale)
            }

            Button {
                showScanner = true
            } label: {
                HStack(spacing: DSSpacing.xs) {
                    DSIconView(.qrScan, size: 23)
                    Text("Сканировать QR-код")
                }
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
                .contentShape(RoundedRectangle.ds(DSRadius.md))
            }
            .buttonStyle(.dsPressScale)
        }
        .padding(.horizontal, DSSpacing.xl)
        .padding(.bottom, DSSpacing.lg)
    }
}
