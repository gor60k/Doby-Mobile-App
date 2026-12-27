import SwiftUI

struct ChatRoomScreen: View {
    private struct PreviewMessage: Identifiable {
        let id = UUID()
        let text: String
        let isOutgoing: Bool
    }

    @Environment(\.dsPalette) private var palette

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
            LazyVStack(spacing: DSSpacing.sm) {
                ForEach(messages) { message in
                    HStack {
                        if message.isOutgoing {
                            Spacer(minLength: 60)
                        }

                        Text(message.text)
                            .dsTextStyle(.body, color: DSColors.textPrimary)
                            .padding(.horizontal, DSSpacing.md)
                            .padding(.vertical, DSSpacing.sm)
                            .background(
                                RoundedRectangle.ds(DSRadius.lg)
                                    .fill(message.isOutgoing ? palette.soft : DSColors.bgSurface)
                            )
                            .overlay(
                                RoundedRectangle.ds(DSRadius.lg)
                                    .stroke(
                                        message.isOutgoing ? palette.border : DSColors.borderHairline,
                                        lineWidth: 1
                                    )
                            )

                        if !message.isOutgoing {
                            Spacer(minLength: 60)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(DSSpacing.screenHorizontal)
        }
        .dsCanvasBackground()
        .scrollDismissesKeyboard(.interactively)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: DSSpacing.xs) {
                    Image("MockUserIcon")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 36, height: 36)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(DSColors.borderHairline, lineWidth: 1)
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Ситтер")
                            .dsTextStyle(.headline, color: DSColors.textPrimary)

                        HStack(spacing: DSSpacing.xxs) {
                            Circle()
                                .fill(DSColors.verified)
                                .frame(width: 8, height: 8)

                            Text("в сети")
                                .dsTextStyle(.caption1, color: DSColors.textSecondary)
                        }
                    }
                }
            }

            ToolbarItem(placement: .bottomBar) {
                let canSend = !trimmedMessageText.isEmpty
                HStack(alignment: .bottom, spacing: DSSpacing.xs) {
                    TextField("Сообщение", text: $messageText, axis: .vertical)
                        .dsTextStyle(.body, color: DSColors.textPrimary)
                        .lineLimit(1...6)

                    Button(action: sendMessage) {
                        ZStack {
                            Circle()
                                .fill(canSend ? palette.primary : DSColors.bgGrouped)
                                .frame(width: 32, height: 32)

                            Image(systemName: "arrow.up")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(canSend ? palette.onPrimary : DSColors.textMuted)
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(!canSend)
                    .accessibilityLabel("Отправить сообщение")
                    .animation(DSMotion.fast, value: canSend)
                }
                .padding(.horizontal, DSSpacing.sm)
            }
        }
    }
}

#Preview("Диалог") {
    NavigationStack {
        ChatRoomScreen()
    }
    .PreviewAppEnvironment()
}

#Preview("Тёмная") {
    NavigationStack {
        ChatRoomScreen()
    }
    .PreviewAppEnvironment(theme: .dark)
}
