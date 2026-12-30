import SwiftUI

struct PrimaryFeedback: View {
    let authorName: String
    let dateText: String
    let rating: Int
    let comment: String

    init(
        authorName: String = "Анна К.",
        dateText: String = "01.04.2026, 14:00",
        rating: Int = 5,
        comment: String = "Я осталась в полном восторге! Это была первая передержка для нашей Лоры, и всё прошло отлично. Ирина каждый день присылала фото и видео, всегда была на связи. Обязательно обратимся ещё раз."
    ) {
        self.authorName = authorName
        self.dateText = dateText
        self.rating = min(max(rating, 0), 5)
        self.comment = comment
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            HStack(alignment: .center, spacing: DSSpacing.sm) {
                Image("ProfileAvatarPlaceholder")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 48, height: 48)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(DSColors.borderHairline, lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                    HStack(alignment: .center) {
                        Text(authorName)
                            .dsTextStyle(.headline, color: DSColors.textPrimary)

                        Spacer(minLength: DSSpacing.xs)

                        Text(dateText)
                            .dsTextStyle(.caption1, color: DSColors.textMuted)
                            .monospacedDigit()
                    }

                    HStack(spacing: DSSpacing.xxs) {
                        ForEach(0..<5, id: \.self) { index in
                            DSIconView(
                                index < rating ? .ratingStarFilled : .ratingStar,
                                size: 14
                            )
                            .foregroundStyle(index < rating ? DSColors.star : DSColors.indicatorInactive)
                        }
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Оценка \(rating) из 5")
                }
            }

            Text(comment)
                .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
        }
        .padding(DSSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dsCardSurface(radius: DSRadius.lg, hasShadow: true)
    }
}

#Preview {
    PrimaryFeedback()
        .padding()
        .dsCanvasBackground()
}
