import SwiftUI

struct ChatScreen: View {
    private struct PreviewChat: Identifiable {
        let id: Int
        let userIcon: String
        let username: String
        let lastMessage: String
        let lastMessageTime: String
    }

    @State private var searchText = ""

    private let chats: [PreviewChat] = [
        .init(
            id: 1,
            userIcon: "MockUserIcon",
            username: "Анна",
            lastMessage: "Здравствуйте! Готова взять питомца на прогулку.",
            lastMessageTime: "11:11"
        ),
        .init(
            id: 2,
            userIcon: "MockUserIcon",
            username: "Максим",
            lastMessage: "Спасибо за отзыв! Буду рад помочь снова.",
            lastMessageTime: "Вчера"
        )
    ]

    private var filteredChats: [PreviewChat] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return chats }
        return chats.filter {
            $0.username.localizedCaseInsensitiveContains(query)
                || $0.lastMessage.localizedCaseInsensitiveContains(query)
        }
    }

    private let openChatroom: (Int) -> Void

    init(openChatroom: @escaping (Int) -> Void) {
        self.openChatroom = openChatroom
    }

    var body: some View {
        Group {
            if filteredChats.isEmpty {
                ContentUnavailableView.search(text: searchText)
            } else {
                ScrollView {
                    DSInsetGroupedCard {
                        ForEach(Array(filteredChats.enumerated()), id: \.element.id) { index, chat in
                            ChatItemView(
                                chatId: chat.id,
                                userIcon: chat.userIcon,
                                username: chat.username,
                                lastMessage: chat.lastMessage,
                                lastMessageTime: chat.lastMessageTime,
                                openChatroom: openChatroom
                            )

                            if index < filteredChats.count - 1 {
                                DSListDivider(insetLeading: 80)
                            }
                        }
                    }
                    .padding(.horizontal, DSSpacing.screenHorizontal)
                    .padding(.vertical, DSSpacing.sm)
                }
                .scrollIndicators(.automatic)
            }
        }
        .dsCanvasBackground()
        .navigationTitle("Чаты")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Поиск"
        )
    }
}

#Preview("Чаты") {
    NavigationStack {
        ChatScreen(
            openChatroom: { _ in }
        )
    }
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    NavigationStack {
        ChatScreen(
            openChatroom: { _ in }
        )
    }
    .PreviewAppEnvironment(theme: .dark)
}
