import SwiftUI

struct ProfileHeaderView: View {
    @Environment(\.dsPalette) private var palette

    let photos: [Photo]
    let username: String?
    let firstName: String?
    let lastName: String?
    let cityName: String?

    let onPhotoTap: (Int) -> Void
    let onQRTap: () -> Void

    @State private var currentPage = 0

    private let heroHeight: CGFloat = 320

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

    private var citySubtitle: String {
        let trimmedCity = cityName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmedCity.isEmpty ? "Город не указан" : trimmedCity
    }

    var body: some View {
        VStack(spacing: 0) {
            ProfileHeroGalleryView(
                currentPage: $currentPage,
                photos: photos,
                height: heroHeight,
                onOpenGallery: onPhotoTap
            ) {
                studioPlaceholder
            }

            frostedIdentityCard
        }
    }

    // MARK: - Studio Placeholder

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

    // MARK: - Frosted Identity Card

    private var frostedIdentityCard: some View {
        DSFrostedHeroCard {
            VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                Text(fullName)
                    .dsTextStyle(.title2, color: DSColors.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)

                HStack(spacing: DSSpacing.xxs) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(DSColors.textSecondary)

                    Text(citySubtitle)
                        .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                        .lineLimit(1)
                }
            }
        } trailing: {
            Button(action: onQRTap) {
                Image(systemName: "qrcode")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(palette.onPrimary)
                    .frame(width: 40, height: 40)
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
        .padding(.horizontal, DSSpacing.screenHorizontal)
        .offset(y: -28)
        .zIndex(1)
    }
}

#Preview("Светлая") {
    ScrollView {
        ProfileHeaderView(
            photos: [],
            username: "anna.smirnova@doby.app",
            firstName: "Анна",
            lastName: "Смирнова",
            cityName: "Москва",
            onPhotoTap: { _ in },
            onQRTap: {}
        )
    }
    .ignoresSafeArea(edges: .top)
    .dsSurfaceBackground()
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    ScrollView {
        ProfileHeaderView(
            photos: [],
            username: "dmitry.volkov@doby.app",
            firstName: "Дмитрий",
            lastName: "Волков",
            cityName: "Санкт-Петербург",
            onPhotoTap: { _ in },
            onQRTap: {}
        )
    }
    .ignoresSafeArea(edges: .top)
    .dsSurfaceBackground()
    .PreviewAppEnvironment(theme: .dark)
}
