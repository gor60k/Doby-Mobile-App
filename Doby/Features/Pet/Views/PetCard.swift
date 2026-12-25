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
        Button(action: {
            openPetProfile()
        }) {
            HStack(spacing: 12) {
                Group {
                    if let fullImageURL {
                        KFImage(fullImageURL)
                            .placeholder {
                                ProgressView()
                            }
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } else {
                        PrimaryAvatarPlaceholder(icon: "pawprint.fill")
                    }
                }
                .frame(width: 80, height: 80)
                .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(name)
                        .font(.headline)
                    
                    Text("Порода: \(breedName)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text(age.yearsString)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(.primary.opacity(0.06), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}
