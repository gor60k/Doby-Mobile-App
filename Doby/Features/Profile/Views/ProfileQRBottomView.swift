import SwiftUI

struct ProfileQRBottomView: View {
    @Environment(PrimaryColorService.self) private var primaryColorService
    
    @Binding var showQRSheet: Bool
    @Binding var showScanner: Bool
    let shareURL: URL?
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button {
                    showQRSheet = false
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.primary)
                        .frame(width: 32, height: 32)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Закрыть")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            if let shareURL {
                ShareLink(item: shareURL) {
                    Text("Поделиться")
                        .font(PrimaryButtonSize.medium.font)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, PrimaryButtonSize.medium.verticalPadding)
                        .background(primaryColorService.primaryColor.color)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
            
            Button("Сканировать QR-код", systemImage: "qrcode") {
                showScanner = true
            }
            .buttonStyle(.plain)
            .foregroundStyle(primaryColorService.primaryColor.color)
            .frame(minHeight: 44)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
        .padding(.horizontal)
        .padding(.bottom, 32)
        .background(Color(.secondarySystemBackground))
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: 24,
                bottomLeadingRadius: 55,
                bottomTrailingRadius: 55,
                topTrailingRadius: 24,
                style: .continuous
            )
        )
        .ignoresSafeArea(.container, edges: .bottom)
    }
}
