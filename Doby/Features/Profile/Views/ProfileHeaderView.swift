import SwiftUI
import Kingfisher

struct ProfileHeaderView: View {
    let uuid: String?
    let photo: Photo?
    let username: String?
    let firstName: String?
    let lastName: String?
    let cityName: String?
    let petsCount: Int

    let showPhotoGallery: () -> Void

    init(
        uuid: String?,
        photo: Photo?,
        username: String?,
        firstName: String?,
        lastName: String?,
        cityName: String?,
        petsCount: Int = 0,
        showPhotoGallery: @escaping () -> Void
    ) {
        self.uuid = uuid
        self.photo = photo
        self.username = username
        self.firstName = firstName
        self.lastName = lastName
        self.cityName = cityName
        self.petsCount = petsCount
        self.showPhotoGallery = showPhotoGallery
    }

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

    private var petsLabel: String? {
        guard petsCount > 0 else { return nil }
        let mod100 = petsCount % 100
        let mod10 = petsCount % 10
        let word: String
        if (11...14).contains(mod100) {
            word = "питомцев"
        } else if mod10 == 1 {
            word = "питомец"
        } else if (2...4).contains(mod10) {
            word = "питомца"
        } else {
            word = "питомцев"
        }
        return "\(petsCount) \(word)"
    }

    var body: some View {
        HStack(alignment: .center, spacing: DSSpacing.md) {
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
                .frame(width: 72, height: 72)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(DSColors.borderHairline, lineWidth: 1)
                )
                .unredacted()
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                Text(fullName)
                    .dsTextStyle(.title2, color: DSColors.textPrimary)
                    .lineLimit(2)

                HStack(spacing: DSSpacing.xxs) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(DSColors.textSecondary)

                    Text(subtitle)
                        .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                        .lineLimit(1)
                }

                if let petsLabel {
                    Text(petsLabel)
                        .dsTextStyle(.caption1, color: DSColors.textMuted)
                        .monospacedDigit()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(DSSpacing.md)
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
            petsCount: 2,
            showPhotoGallery: {}
        )
        .padding()
        .dsCanvasBackground()
    }
    .PreviewAppEnvironment()
}
