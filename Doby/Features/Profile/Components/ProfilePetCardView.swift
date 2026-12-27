import SwiftUI
import Kingfisher

struct ProfilePetCardView: View {
    @Environment(\.dsPalette) private var palette

    let id: Int
    let imageURL: String?
    let name: String
    let breedName: String
    let age: Int
    let gender: PetGender
    let description: String?

    let openPetProfile: (Int) -> Void

    private let baseURL: URL = APIConstants.getImageBaseURL()

    private var fullImageURL: URL? {
        guard let imageURL, !imageURL.isEmpty else { return nil }
        return baseURL.appendingPathComponent(imageURL)
    }

    private var genderText: String {
        switch gender {
        case .male: "Мальчик"
        case .female: "Девочка"
        }
    }

    private var photoRadius: CGFloat {
        DSRadius.nested(outer: DSRadius.lg, padding: DSSpacing.xs)
    }

    var body: some View {
        Button {
            openPetProfile(id)
        } label: {
            HStack(alignment: .center, spacing: DSSpacing.sm) {
                petPhoto
                petInfo
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(DSColors.textMuted)
            }
            .padding(DSSpacing.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
            .dsCardSurface(radius: DSRadius.lg, hasShadow: true)
            .contentShape(RoundedRectangle.ds(DSRadius.lg))
        }
        .buttonStyle(.plain)
    }

    private var petPhoto: some View {
        Color.clear
            .frame(width: 104, height: 124)
            .background(palette.studio)
            .overlay {
                if let fullImageURL {
                    KFImage(fullImageURL)
                        .placeholder {
                            ProgressView()
                                .tint(palette.ink)
                        }
                        .resizable()
                        .scaledToFill()
                } else {
                    Image("PetAvatarPlaceholder")
                        .resizable()
                        .scaledToFill()
                }
            }
            .clipShape(RoundedRectangle.ds(photoRadius))
            .overlay(
                RoundedRectangle.ds(photoRadius)
                    .stroke(DSColors.borderHairline, lineWidth: 1)
            )
    }

    private var petInfo: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            Text(name)
                .dsTextStyle(.title3, color: DSColors.textPrimary)
                .lineLimit(1)

            Text(breedName)
                .dsTextStyle(.footnote, color: DSColors.textSecondary)
                .lineLimit(1)

            Text("\(genderText) · \(age.yearsString)")
                .dsTextStyle(.caption1, color: DSColors.textMuted)
                .monospacedDigit()
                .padding(.top, DSSpacing.xxs)

            if let description, !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(description)
                    .dsTextStyle(.caption1, color: DSColors.textSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .padding(.top, DSSpacing.xxs)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}
