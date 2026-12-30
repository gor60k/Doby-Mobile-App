import SwiftUI
import Kingfisher

struct PetCard: View {
    let id: Int
    let imageURL: String?
    let name: String
    let breedName: String
    let age: Int

    let openPetProfile: () -> Void

    private let baseURL = APIConstants.getImageBaseURL()

    private var fullImageURL: URL? {
        guard let imageURL, !imageURL.isEmpty else { return nil }
        return baseURL.appendingPathComponent(imageURL)
    }

    var body: some View {
        Button(action: openPetProfile) {
            HStack(spacing: DSSpacing.sm) {
                Group {
                    if let fullImageURL {
                        KFImage(fullImageURL)
                            .placeholder {
                                ProgressView()
                            }
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } else {
                        PrimaryAvatarPlaceholder(icon: .petAbout)
                    }
                }
                .frame(width: 68, height: 68)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(DSColors.borderHairline, lineWidth: 1)
                )

                VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                    Text(name)
                        .dsTextStyle(.headline, color: DSColors.textPrimary)
                        .lineLimit(1)

                    Text("\(breedName) · \(age.yearsString)")
                        .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                        .monospacedDigit()
                        .lineLimit(2)
                }

                Spacer(minLength: DSSpacing.xs)

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(DSColors.textMuted)
            }
            .padding(DSSpacing.md)
            .dsCardSurface(radius: DSRadius.lg, hasShadow: true)
            .contentShape(RoundedRectangle.ds(DSRadius.lg))
        }
        .buttonStyle(.dsPressScale)
    }
}
