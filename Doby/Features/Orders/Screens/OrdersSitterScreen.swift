import SwiftUI

struct OrdersSitterScreen: View {
    let orderType: OrderType

    init(orderType: OrderType = .boarding) {
        self.orderType = orderType
    }

    private var priceUnit: String {
        switch orderType {
        case .boarding: "за сутки"
        case .walking: "за прогулку"
        case .daycare: "за визит"
        }
    }

    private var navigationTitle: String {
        switch orderType {
        case .boarding: "Передержка"
        case .walking: "Выгул"
        case .daycare: "Няня"
        }
    }

    private let sitters: [DogSitter] = [
        .init(
            id: 1,
            avatar: "person.crop.circle.fill",
            name: "Анна",
            city: "Москва",
            price: 1800,
            repeatOrders: 12,
            rating: 4.9,
            reviewsCount: 84
        ),
        .init(
            id: 2,
            avatar: "person.crop.circle.fill",
            name: "Максим",
            city: "Санкт-Петербург",
            price: 1500,
            repeatOrders: nil,
            rating: 4.5,
            reviewsCount: 51
        ),
        .init(
            id: 3,
            avatar: "person.crop.circle.fill",
            name: "Екатерина",
            city: "Казань",
            price: 2200,
            repeatOrders: 27,
            rating: 5.0,
            reviewsCount: 136
        )
    ]

    var body: some View {
        ScrollView {
            LazyVStack(spacing: DSSpacing.sm) {
                ForEach(sitters) { sitter in
                    SitterCard(sitter: sitter, priceUnit: priceUnit)
                }
            }
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .padding(.vertical, DSSpacing.md)
        }
        .dsCanvasBackground()
        .navigationTitle(navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct SitterCard: View {
    let sitter: DogSitter
    let priceUnit: String

    private static let ruLocale = Locale(identifier: "ru_RU")

    private var formattedPrice: String {
        "\(sitter.price.formatted(.number.locale(Self.ruLocale))) ₽"
    }

    private var formattedRating: String {
        sitter.rating.formatted(
            .number
                .precision(.fractionLength(1))
                .locale(Self.ruLocale)
        )
    }

    private var reviewsLabel: String {
        let count = abs(sitter.reviewsCount)
        let mod100 = count % 100
        let mod10 = count % 10
        let word: String
        if (11...14).contains(mod100) {
            word = "отзывов"
        } else if mod10 == 1 {
            word = "отзыв"
        } else if (2...4).contains(mod10) {
            word = "отзыва"
        } else {
            word = "отзывов"
        }
        return "\(sitter.reviewsCount) \(word)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            HStack(alignment: .top, spacing: DSSpacing.sm) {
                PrimaryAvatarPlaceholder(icon: "person.fill")
                    .frame(width: 56, height: 56)
                    .overlay(
                        Circle()
                            .stroke(DSColors.borderHairline, lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                    HStack(spacing: DSSpacing.xxs) {
                        Text(sitter.name)
                            .dsTextStyle(.headline, color: DSColors.textPrimary)

                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(DSColors.verified)
                    }

                    HStack(spacing: DSSpacing.xxs) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 12, weight: .medium))
                        Text(sitter.city)
                            .dsTextStyle(.footnote)
                    }
                    .foregroundStyle(DSColors.textSecondary)
                }

                Spacer(minLength: DSSpacing.xs)

                VStack(alignment: .trailing, spacing: 2) {
                    Text(formattedPrice)
                        .dsTextStyle(.price, color: DSColors.textPrimary)

                    Text(priceUnit)
                        .dsTextStyle(.caption1, color: DSColors.textMuted)
                }
            }

            HStack(spacing: DSSpacing.xs) {
                HStack(spacing: DSSpacing.xxs) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(DSColors.star)

                    Text(formattedRating)
                        .dsTextStyle(.footnote, color: DSColors.textPrimary)
                        .monospacedDigit()
                }

                Text("·")
                    .dsTextStyle(.footnote, color: DSColors.textMuted)

                Text(reviewsLabel)
                    .dsTextStyle(.footnote, color: DSColors.textSecondary)
                    .monospacedDigit()

                if let repeatOrders = sitter.repeatOrders {
                    Spacer(minLength: DSSpacing.xs)

                    HStack(spacing: DSSpacing.xxs) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 12, weight: .medium))
                        Text("Повторных: \(repeatOrders)")
                            .dsTextStyle(.caption1)
                            .monospacedDigit()
                    }
                    .foregroundStyle(DSColors.textSecondary)
                }
            }
        }
        .padding(DSSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dsCardSurface(radius: DSRadius.lg, hasShadow: true)
    }
}

private struct DogSitter: Identifiable {
    let id: Int
    let avatar: String
    let name: String
    let city: String
    let price: Int
    let repeatOrders: Int?
    let rating: Double
    let reviewsCount: Int
}

#Preview("Передержка") {
    NavigationStack {
        OrdersSitterScreen(orderType: .boarding)
    }
    .PreviewAppEnvironment()
}

#Preview("Выгул") {
    NavigationStack {
        OrdersSitterScreen(orderType: .walking)
    }
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    NavigationStack {
        OrdersSitterScreen(orderType: .boarding)
    }
    .PreviewAppEnvironment(theme: .dark)
}
