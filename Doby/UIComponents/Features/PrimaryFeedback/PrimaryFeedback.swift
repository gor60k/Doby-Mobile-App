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
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                Image("ProfileAvatarPlaceholder")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 56, height: 56)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                    )
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .center) {
                        Text(authorName)
                            .style(AppTextStyle.Presets.bodyBold)
                        
                        Spacer(minLength: 8)
                        
                        Text(dateText)
                            .style(AppTextStyle.Presets.footnoteRegular)
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack(spacing: 4) {
                        ForEach(0..<5, id: \.self) { index in
                            Image(systemName: index < rating ? "star.fill" : "star")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.yellow)
                        }
                    }
                }
            }
            
            Text(comment)
                .style(AppTextStyle.Presets.bodySemibold)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }
}

#Preview {
    VStack {
        PrimaryFeedback()
    }
    .padding()
}
