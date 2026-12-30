import SwiftUI

struct ChatItemView: View {
    let chatId: Int
    let userIcon: String
    let username: String
    let lastMessage: String
    let lastMessageTime: String
    let openChatroom: (Int) -> Void

    var body: some View {
        Button {
            openChatroom(chatId)
        } label: {
            HStack(alignment: .center, spacing: DSSpacing.sm) {
                Image(userIcon)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 52, height: 52)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(DSColors.borderHairline, lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                    HStack(alignment: .center) {
                        Text(username)
                            .dsTextStyle(.headline, color: DSColors.textPrimary)
                            .lineLimit(1)

                        Spacer(minLength: DSSpacing.xs)

                        Text(lastMessageTime)
                            .dsTextStyle(.caption1, color: DSColors.textMuted)
                            .monospacedDigit()
                    }

                    Text(lastMessage)
                        .dsTextStyle(.subheadline, color: DSColors.textSecondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, DSSpacing.md)
            .padding(.vertical, DSSpacing.sm)
            .contentShape(Rectangle())
        }
        .buttonStyle(DSPressScaleButtonStyle(scale: 0.99, pressedOpacity: 0.88))
    }
}

#Preview {
    DSInsetGroupedCard {
        ChatItemView(
            chatId: 1,
            userIcon: "MockUserIcon",
            username: "Анна",
            lastMessage: "Здравствуйте! Готова взять питомца на прогулку.",
            lastMessageTime: "11:56",
            openChatroom: { _ in }
        )
    }
    .padding()
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
