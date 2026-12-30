import SwiftUI

struct ProfileHeroMediaView: View {
    @Environment(\.dsPalette) private var palette

    let photos: [Photo]
    let firstName: String?
    let lastName: String?
    let height: CGFloat
    let onPhotoTap: (Int) -> Void

    @State private var currentPage = 0

    init(
        photos: [Photo],
        firstName: String?,
        lastName: String?,
        height: CGFloat = 320,
        onPhotoTap: @escaping (Int) -> Void
    ) {
        self.photos = photos
        self.firstName = firstName
        self.lastName = lastName
        self.height = height
        self.onPhotoTap = onPhotoTap
    }

    private var initials: String? {
        let first = firstName?.trimmingCharacters(in: .whitespacesAndNewlines).first
        let last = lastName?.trimmingCharacters(in: .whitespacesAndNewlines).first

        switch (first, last) {
        case let (f?, l?):
            return "\(f)\(l)".uppercased()
        case let (f?, nil):
            return String(f).uppercased()
        case let (nil, l?):
            return String(l).uppercased()
        case (nil, nil):
            return nil
        }
    }

    var body: some View {
        ProfileHeroGalleryView(
            currentPage: $currentPage,
            photos: photos,
            height: height,
            onOpenGallery: onPhotoTap
        ) {
            studioPlaceholder
        }
    }

    private var studioPlaceholder: some View {
        VStack(spacing: DSSpacing.sm) {
            ZStack {
                Circle()
                    .fill(palette.soft)
                    .frame(width: 104, height: 104)
                    .overlay(
                        Circle()
                            .stroke(DSColors.borderGlass, lineWidth: 1)
                    )
                    .dsShadow(.frosted)

                if let initials {
                    Text(initials)
                        .font(.system(size: 36, weight: .semibold, design: .rounded))
                        .foregroundStyle(palette.ink)
                } else {
                    Image(systemName: "person.fill")
                        .font(.system(size: 40, weight: .medium))
                        .foregroundStyle(palette.ink)
                }
            }
        }
        .padding(.top, DSSpacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ProfileIdentityCardView: View {
    @Environment(\.dsPalette) private var palette

    let username: String?
    let firstName: String?
    let lastName: String?
    let cityName: String?
    let isCompact: Bool
    let onQRTap: () -> Void

    init(
        username: String?,
        firstName: String?,
        lastName: String?,
        cityName: String?,
        isCompact: Bool = false,
        onQRTap: @escaping () -> Void
    ) {
        self.username = username
        self.firstName = firstName
        self.lastName = lastName
        self.cityName = cityName
        self.isCompact = isCompact
        self.onQRTap = onQRTap
    }

    private var fullName: String {
        let parts = [firstName, lastName]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        if !parts.isEmpty {
            return parts.joined(separator: " ")
        }

        let trimmedUsername = username?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !trimmedUsername.isEmpty {
            return trimmedUsername
        }

        return "Пользователь Doby"
    }

    private var citySubtitle: String {
        let trimmedCity = cityName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmedCity.isEmpty ? "Город не указан" : trimmedCity
    }

    var body: some View {
        let badgeSize: CGFloat = isCompact ? 36 : 40
        let iconSize: CGFloat = isCompact ? 16 : 18

        DSFrostedHeroCard(isCompact: isCompact) {
            VStack(alignment: .leading, spacing: isCompact ? 2 : DSSpacing.xxs) {
                Text(fullName)
                    .dsTextStyle(isCompact ? .headline : .title2, color: DSColors.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)

                HStack(spacing: DSSpacing.xxs) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: isCompact ? 11 : 13, weight: .medium))
                        .foregroundStyle(DSColors.textSecondary)

                    Text(citySubtitle)
                        .dsTextStyle(isCompact ? .caption1 : .subheadline, color: DSColors.textSecondary)
                        .lineLimit(1)
                }
            }
        } trailing: {
            Button(action: onQRTap) {
                Image(systemName: "qrcode")
                    .font(.system(size: iconSize, weight: .semibold))
                    .foregroundStyle(palette.onPrimary)
                    .frame(width: badgeSize, height: badgeSize)
                    .background(
                        RoundedRectangle.ds(DSRadius.sm)
                            .fill(palette.primary)
                    )
                    .frame(width: DSSpacing.minTouchTarget, height: DSSpacing.minTouchTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("QR-код профиля")
        }
        .animation(DSMotion.standard, value: isCompact)
    }
}

#Preview("Обычная и компактная") {
    ZStack {
        DSAccentPalette.honeyAmber.studio.ignoresSafeArea()

        VStack(spacing: DSSpacing.md) {
            ProfileIdentityCardView(
                username: "anna.smirnova@doby.app",
                firstName: "Анна",
                lastName: "Смирнова",
                cityName: "Москва",
                isCompact: false,
                onQRTap: {}
            )

            ProfileIdentityCardView(
                username: "anna.smirnova@doby.app",
                firstName: "Анна",
                lastName: "Смирнова",
                cityName: "Москва",
                isCompact: true,
                onQRTap: {}
            )
        }
        .padding(.horizontal, DSSpacing.screenHorizontal)
    }
    .PreviewAppEnvironment()
}
