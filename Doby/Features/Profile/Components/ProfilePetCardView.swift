import SwiftUI
import Kingfisher

struct ProfilePetCardView: View {
    @Environment(PrimaryColorService.self) var primaryColorService
    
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

    private var genderLabel: String {
        switch gender {
        case .male: "Мальчик"
        case .female: "Девочка"
        }
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Group {
                if let fullImageURL {
                    KFImage(fullImageURL)
                        .placeholder {
                            ProgressView()
                        }
                        .resizable()
                        .scaledToFill()
                } else {
                    Image("PetAvatarPlaceholder")
                        .resizable()
                        .scaledToFill()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
            
            VStack(alignment: .leading) {
                Text(name)
                    .font(.system(.title2, design: .rounded, weight: .semibold))
                    .foregroundStyle(primaryColorService.primaryColor.color)

                Text(breedName)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    Label(age.yearsString, systemImage: "calendar")
                    Label(genderLabel, systemImage: "pawprint")
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                Divider()
                    .padding(.vertical, 4)

                if let description, !description.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Обо мне")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.secondary)

                        Text(description)
                            .font(.system(.footnote, design: .rounded))
                            .foregroundStyle(.primary)
                            .lineLimit(3)
                    }
                } else {
                    Text("Описание не заполнено")
                        .font(.system(.footnote, design: .rounded))
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                }
            
                Spacer()
                
                Button {
                    openPetProfile(id)
                } label: {
                    Text("Подробнее")
                        .font(.system(.caption, design: .rounded, weight: .medium))
                        .foregroundStyle(.white)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 12)
                        .background(RoundedRectangle(cornerRadius: 12).fill(primaryColorService.primaryColor.color))
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
        }
        .frame(maxWidth: .infinity, maxHeight: 200)
        .background(primaryColorService.primaryColor.color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
