import SwiftUI
import Kingfisher

struct ProfileHeaderView: View {
    let uuid: String?
    let photo: Photo?
    let username: String?
    let firstName: String?
    let lastName: String?
    let cityName: String?

    let showPhotoGallery: () -> Void

    private let baseURL: URL = APIConstants.getImageBaseURL()

    private var imageURL: URL? {
        guard let photo, !photo.imageURL.isEmpty else { return nil }
        return baseURL.appendingPathComponent(photo.imageURL)
    }

    private var fullName: String {
        if let firstName, !firstName.isEmpty {
            if let lastName, !lastName.isEmpty {
                return "\(firstName) \(lastName)"
            }
            return firstName
        }

        if let username, !username.isEmpty {
            return username
        }

        return "Пользователь Doby"
    }

    private var subtitle: String {
        if let cityName, !cityName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return cityName
        }
        return "Город не указан"
    }

    var body: some View {
        VStack(spacing: DSSpacing.sm) {
            Button(action: showPhotoGallery) {
                Group {
                    if let imageURL {
                        KFImage(imageURL)
                            .placeholder {
                                PrimaryAvatarPlaceholder(icon: "person.fill")
                            }
                            .resizable()
                            .scaledToFill()
                    } else {
                        PrimaryAvatarPlaceholder(icon: "person.fill")
                    }
                }
                .frame(width: 96, height: 96)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(DSColors.borderHairline, lineWidth: 1)
                )
                .unredacted()
            }
            .buttonStyle(.plain)

            VStack(spacing: DSSpacing.xxs) {
                Text(fullName)
                    .dsTextStyle(.title2, color: DSColors.textPrimary)
                    .multilineTextAlignment(.center)

                HStack(spacing: DSSpacing.xxs) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(DSColors.textSecondary)

                    Text(subtitle)
                        .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DSSpacing.md)
        .padding(.horizontal, DSSpacing.md)
        .dsCardSurface(radius: DSRadius.lg, hasShadow: true)
    }
}

#Preview {
    NavigationStack {
        ProfileHeaderView(
            uuid: "228",
            photo: nil,
            username: "Анна",
            firstName: "Анна",
            lastName: "Петрова",
            cityName: "Москва",
            showPhotoGallery: {}
        )
        .padding()
        .dsCanvasBackground()
    }
    .PreviewAppEnvironment()
}
