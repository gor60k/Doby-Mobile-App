import SwiftUI
import Kingfisher

struct ProfilePetCardView: View {
    enum Style {
        case wide
        case carousel
    }

    private struct MetricItem: Identifiable {
        let id: String
        let label: String
        let value: String
    }

    @Environment(\.dsPalette) private var palette

    let id: Int
    let imageURL: String?
    let name: String
    let breedName: String
    let age: Int
    let gender: PetGender
    let weight: Int
    let height: Int
    let description: String?
    let style: Style

    let openPetProfile: (Int) -> Void

    private let baseURL: URL = APIConstants.getImageBaseURL()

    private var fullImageURL: URL? {
        guard let imageURL, !imageURL.isEmpty else { return nil }
        return baseURL.appendingPathComponent(imageURL)
    }

    private var trimmedDescription: String? {
        let value = description?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return value.isEmpty ? nil : value
    }

    private var metrics: [MetricItem] {
        var items: [MetricItem] = [
            MetricItem(id: "age", label: "Возраст", value: age.yearsString)
        ]

        if weight > 0 {
            items.append(MetricItem(id: "weight", label: "Вес", value: "\(weight) кг"))
        }

        if height > 0 {
            items.append(MetricItem(id: "height", label: "Рост", value: "\(height) см"))
        }

        return items
    }

    private var widePhotoRadius: CGFloat {
        DSRadius.nested(outer: DSRadius.xl, padding: DSSpacing.sm)
    }

    var body: some View {
        Button {
            openPetProfile(id)
        } label: {
            switch style {
            case .wide:
                wideCard
            case .carousel:
                carouselCard
            }
        }
        .buttonStyle(PetCardPressStyle())
    }

    // MARK: - Wide Layout (Single Pet)

    private var wideCard: some View {
        HStack(alignment: .top, spacing: DSSpacing.sm) {
            petPhotoView
                .frame(width: 108, height: 132)
                .clipShape(RoundedRectangle.ds(widePhotoRadius))
                .overlay(
                    RoundedRectangle.ds(widePhotoRadius)
                        .stroke(DSColors.borderHairline, lineWidth: 1)
                )

            VStack(alignment: .leading, spacing: DSSpacing.xs) {
                HStack(alignment: .top, spacing: DSSpacing.xs) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(name)
                            .dsTextStyle(.title3, color: DSColors.textPrimary)
                            .lineLimit(1)

                        Text(breedName)
                            .dsTextStyle(.footnote, color: DSColors.textSecondary)
                            .lineLimit(1)
                    }

                    Spacer(minLength: DSSpacing.xxs)

                    genderBadge
                }

                metricsRow

                if let trimmedDescription {
                    Text(trimmedDescription)
                        .dsTextStyle(.caption1, color: DSColors.textSecondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(DSSpacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dsCardSurface(radius: DSRadius.xl, hasShadow: true)
        .contentShape(RoundedRectangle.ds(DSRadius.xl))
    }

    // MARK: - Carousel Layout (Multiple Pets)

    private var carouselCard: some View {
        VStack(spacing: 0) {
            petPhotoView
                .frame(maxWidth: .infinity)
                .frame(height: 148)
                .clipped()

            HStack(alignment: .center, spacing: DSSpacing.xs) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .dsTextStyle(.headline, color: DSColors.textPrimary)
                        .lineLimit(1)

                    Text(breedName)
                        .dsTextStyle(.caption1, color: DSColors.textSecondary)
                        .lineLimit(1)
                }

                Spacer(minLength: DSSpacing.xxs)

                genderBadge
            }
            .padding(.horizontal, DSSpacing.sm)
            .padding(.vertical, DSSpacing.xs)
            .dsFrostedSurface(radius: DSRadius.sm)
            .padding(.horizontal, DSSpacing.sm)
            .offset(y: -DSSpacing.lg)
            .zIndex(1)

            metricsRow
                .padding(.horizontal, DSSpacing.sm)
                .padding(.top, -DSSpacing.sm)
                .padding(.bottom, DSSpacing.sm)
        }
        .frame(width: 240)
        .background(DSColors.bgSurface)
        .clipShape(RoundedRectangle.ds(DSRadius.xl))
        .overlay(
            RoundedRectangle.ds(DSRadius.xl)
                .stroke(DSColors.borderHairline, lineWidth: 1)
        )
        .dsShadow(.subtle)
        .contentShape(RoundedRectangle.ds(DSRadius.xl))
    }

    // MARK: - Shared Parts

    private var petPhotoView: some View {
        Color.clear
            .background(palette.studio)
            .overlay {
                if let fullImageURL {
                    KFImage(fullImageURL)
                        .placeholder {
                            ProgressView()
                                .tint(palette.onPrimary)
                        }
                        .resizable()
                        .scaledToFill()
                } else {
                    Image("PetAvatarPlaceholder")
                        .resizable()
                        .scaledToFill()
                }
            }
    }

    private var genderBadge: some View {
        Text(gender == .male ? "♂" : "♀")
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(palette.onPrimary)
            .frame(width: 28, height: 28)
            .background(
                RoundedRectangle.ds(DSRadius.xs)
                    .fill(palette.primary)
            )
            .accessibilityLabel(gender.displayName)
    }

    private var metricsRow: some View {
        HStack(spacing: DSSpacing.xxs) {
            ForEach(metrics) { metric in
                VStack(alignment: .leading, spacing: 2) {
                    Text(metric.label)
                        .dsTextStyle(.caption1, color: DSColors.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    Text(metric.value)
                        .dsTextStyle(.footnote, color: palette.ink, weight: .semibold)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, DSSpacing.xs)
                .padding(.vertical, DSSpacing.xs)
                .background(
                    RoundedRectangle.ds(DSRadius.xs)
                        .fill(palette.soft)
                )
            }
        }
    }
}

private struct PetCardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? DSMotion.pressScale : 1)
            .animation(DSMotion.fast, value: configuration.isPressed)
    }
}

#Preview("Широкая (1 питомец)") {
    let pet = PreviewFixtures.petVarya
    ProfilePetCardView(
        id: pet.id,
        imageURL: nil,
        name: pet.name,
        breedName: pet.breedName,
        age: pet.age,
        gender: pet.gender,
        weight: pet.weight,
        height: pet.height,
        description: pet.additionalInfo,
        style: .wide,
        openPetProfile: { _ in }
    )
    .padding()
    .dsSurfaceBackground()
    .PreviewAppEnvironment()
}

#Preview("Карусель (mini-hero)") {
    HStack(spacing: DSSpacing.sm) {
        ForEach(PreviewFixtures.pets.prefix(2)) { pet in
            ProfilePetCardView(
                id: pet.id,
                imageURL: nil,
                name: pet.name,
                breedName: pet.breedName,
                age: pet.age,
                gender: pet.gender,
                weight: pet.weight,
                height: pet.height,
                description: pet.additionalInfo,
                style: .carousel,
                openPetProfile: { _ in }
            )
        }
    }
    .padding()
    .dsSurfaceBackground()
    .PreviewAppEnvironment()
}
