import SwiftUI

struct ChatRoomScreen: View {
    private struct PreviewMessage: Identifiable {
        let id = UUID()
        let text: String
        let isOutgoing: Bool
    }

    @Environment(PrimaryColorService.self) private var primaryColorService
    
    @State private var messageText = ""
    @State private var messages: [PreviewMessage] = [
        .init(text: "Здравствуйте! Готова взять вашего питомца на прогулку.", isOutgoing: false),
        .init(text: "Отлично, давайте договоримся на 18:00.", isOutgoing: true)
    ]

    private var trimmedMessageText: String {
        messageText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func sendMessage() {
        let text = trimmedMessageText
        guard !text.isEmpty else { return }
        messages.append(.init(text: text, isOutgoing: true))
        messageText = ""
    }
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(messages) { message in
                    HStack {
                        if message.isOutgoing {
                            Spacer(minLength: 60)
                        }
                        
                        Text(message.text)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(
                                message.isOutgoing
                                    ? primaryColorService.primaryColor.color.opacity(0.15)
                                    : Color(.secondarySystemBackground)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        
                        if !message.isOutgoing {
                            Spacer(minLength: 60)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding()
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 12) {
                    Image("MockUserIcon")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 36, height: 36)
                        .clipShape(Circle())
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Ситтер")
                            .font(.headline)
                        
                        Text("в сети")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            
            ToolbarItem(placement: .bottomBar) {
                HStack(alignment: .bottom, spacing: 10) {
                    TextField("Сообщение", text: $messageText, axis: .vertical)
                        .lineLimit(1...6)
                    
                    if !trimmedMessageText.isEmpty {
                        Button(action: sendMessage) {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(primaryColorService.primaryColor.color)
                        }
                        .accessibilityLabel("Отправить сообщение")
                        .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 12)
                .animation(.easeInOut(duration: 0.2), value: trimmedMessageText.isEmpty)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ChatRoomScreen()
    }
    .PreviewAppEnvironment()
}
