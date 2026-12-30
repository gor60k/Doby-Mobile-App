import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

struct ChatRoomScreen: View {
    private static let bottomAnchorID = "chat-room-bottom-anchor"
    private static let allowedFileTypes: [UTType] = [.pdf, .plainText, .image, .data]

    let participant: ChatRoomParticipant

    @FocusState private var isComposerFocused: Bool

    @State private var messageText = ""
    @State private var pendingAttachments: [ChatAttachment] = []
    @State private var messages: [ChatRoomMessage] = ChatRoomMessage.previewConversation()
    @State private var isAtBottom = true

    @State private var isPhotoPickerPresented = false
    @State private var selectedPhotoItems: [PhotosPickerItem] = []
    @State private var isFileImporterPresented = false

    @State private var voiceNoticeToken: UUID?
    @State private var attachmentErrorMessage: String?

    @State private var sendFeedbackTrigger = 0
    @State private var voiceFeedbackTrigger = 0

    init(participant: ChatRoomParticipant = .sitterPreview) {
        self.participant = participant
    }

    private var trimmedMessageText: String {
        messageText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Body

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(messages.enumerated()), id: \.element.id) { index, message in
                        if ChatMessageGrouping.shouldShowDateSeparator(at: index, in: messages) {
                            ChatDateSeparatorView(
                                title: ChatRoomFormatting.dateSeparator(message.timestamp)
                            )
                        }

                        let position = ChatMessageGrouping.groupPosition(for: index, in: messages)
                        ChatMessageBubbleView(
                            message: message,
                            groupPosition: position
                        )
                        .padding(.top, ChatMessageGrouping.topSpacing(for: position))
                        .id(message.id)
                    }

                    Color.clear
                        .frame(height: DSSpacing.xs)
                        .id(Self.bottomAnchorID)
                        .onScrollVisibilityChange(threshold: 0.1) { isVisible in
                            isAtBottom = isVisible
                        }
                }
                .padding(.horizontal, DSSpacing.screenHorizontal)
                .padding(.bottom, DSSpacing.xs)
            }
            .defaultScrollAnchor(.bottom)
            .scrollDismissesKeyboard(.interactively)
            .scrollIndicators(.automatic)
            .dsCanvasBackground()
            .overlay(alignment: .bottom) {
                if voiceNoticeToken != nil {
                    voiceUnavailableBanner
                        .padding(.horizontal, DSSpacing.screenHorizontal)
                        .padding(
                            .bottom,
                            isAtBottom ? DSSpacing.sm : DSSpacing.minTouchTarget + DSSpacing.md
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .overlay(alignment: .bottomTrailing) {
                if !isAtBottom {
                    scrollToBottomButton {
                        withAnimation(DSMotion.standard) {
                            proxy.scrollTo(Self.bottomAnchorID, anchor: .bottom)
                        }
                    }
                    .padding(.trailing, DSSpacing.screenHorizontal)
                    .padding(.bottom, DSSpacing.sm)
                    .transition(.scale(scale: 0.85).combined(with: .opacity))
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                ChatComposerBar(
                    text: $messageText,
                    pendingAttachments: pendingAttachments,
                    isFocused: $isComposerFocused,
                    onPickPhoto: { isPhotoPickerPresented = true },
                    onPickFile: { isFileImporterPresented = true },
                    onRemoveAttachment: removeAttachment,
                    onSend: sendMessage,
                    onVoiceTap: showVoiceUnavailableNotice
                )
            }
            .onChange(of: messages.count) { _, _ in
                withAnimation(DSMotion.standard) {
                    proxy.scrollTo(Self.bottomAnchorID, anchor: .bottom)
                }
            }
            .onChange(of: isComposerFocused) { _, focused in
                guard focused else { return }
                withAnimation(DSMotion.standard) {
                    proxy.scrollTo(Self.bottomAnchorID, anchor: .bottom)
                }
            }
            .animation(DSMotion.fast, value: isAtBottom)
            .animation(DSMotion.fast, value: voiceNoticeToken)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                headerTitleView
            }

            ToolbarItem(placement: .topBarTrailing) {
                headerAvatarView
            }
            .sharedBackgroundVisibility(.hidden)
        }
        .photosPicker(
            isPresented: $isPhotoPickerPresented,
            selection: $selectedPhotoItems,
            maxSelectionCount: 4,
            matching: .images
        )
        .task(id: selectedPhotoItems) {
            await loadSelectedPhotos()
        }
        .fileImporter(
            isPresented: $isFileImporterPresented,
            allowedContentTypes: Self.allowedFileTypes,
            allowsMultipleSelection: false,
            onCompletion: handleFileImport
        )
        .task(id: voiceNoticeToken) {
            guard let activeToken = voiceNoticeToken else { return }
            try? await Task.sleep(for: .seconds(2.2))
            guard !Task.isCancelled, voiceNoticeToken == activeToken else { return }
            voiceNoticeToken = nil
        }
        .alert(
            "Не удалось прикрепить файл",
            isPresented: Binding(
                get: { attachmentErrorMessage != nil },
                set: { if !$0 { attachmentErrorMessage = nil } }
            )
        ) {
            Button("ОК", role: .cancel) {}
        } message: {
            Text(attachmentErrorMessage ?? "")
        }
        .sensoryFeedback(.impact(weight: .light), trigger: sendFeedbackTrigger)
        .sensoryFeedback(.selection, trigger: voiceFeedbackTrigger)
    }

    // MARK: - Subviews

    private var headerTitleView: some View {
        VStack(spacing: 2) {
            Text(participant.name)
                .dsTextStyle(.callout, color: DSColors.textPrimary, weight: .semibold)
                .lineLimit(1)

            HStack(spacing: DSSpacing.xxs) {
                if participant.isOnline {
                    Circle()
                        .fill(DSColors.verified)
                        .frame(width: 6, height: 6)
                }

                Text(participant.statusText)
                    .dsTextStyle(.caption1, color: DSColors.textSecondary)
                    .lineLimit(1)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var headerAvatarView: some View {
        Image(participant.avatarAsset)
            .resizable()
            .scaledToFill()
            .frame(width: 36, height: 36)
            .clipShape(.circle)
            .overlay(
                Circle()
                    .stroke(DSColors.borderHairline, lineWidth: 1)
            )
            .accessibilityHidden(true)
    }

    private var voiceUnavailableBanner: some View {
        HStack(spacing: DSSpacing.xs) {
            Image(systemName: "mic")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(DSColors.textSecondary)

            Text("Голосовые сообщения появятся позже")
                .dsTextStyle(.footnote, color: DSColors.textPrimary)
        }
        .padding(.horizontal, DSSpacing.md)
        .padding(.vertical, DSSpacing.xs)
        .background(
            Capsule()
                .fill(DSColors.bgSurface)
        )
        .overlay(
            Capsule()
                .stroke(DSColors.borderHairline, lineWidth: 1)
        )
        .dsShadow(.floating)
    }

    private func scrollToBottomButton(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: "chevron.down")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(DSColors.textPrimary)
                .frame(width: 36, height: 36)
                .background(
                    Circle()
                        .fill(DSColors.bgSurface)
                )
                .overlay(
                    Circle()
                        .stroke(DSColors.borderHairline, lineWidth: 1)
                )
                .dsShadow(.floating)
                .frame(width: DSSpacing.minTouchTarget, height: DSSpacing.minTouchTarget)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Прокрутить к последним сообщениям")
    }

    // MARK: - Actions

    private func sendMessage() {
        let text = trimmedMessageText
        guard !text.isEmpty || !pendingAttachments.isEmpty else { return }

        messages.append(
            ChatRoomMessage(
                text: text,
                attachments: pendingAttachments,
                isOutgoing: true,
                timestamp: Date(),
                status: .sent
            )
        )
        messageText = ""
        pendingAttachments = []
        sendFeedbackTrigger += 1
    }

    private func removeAttachment(id: UUID) {
        pendingAttachments.removeAll { $0.id == id }
    }

    private func showVoiceUnavailableNotice() {
        voiceFeedbackTrigger += 1
        voiceNoticeToken = UUID()
    }

    private func loadSelectedPhotos() async {
        guard !selectedPhotoItems.isEmpty else { return }
        let itemsToProcess = selectedPhotoItems

        var loaded: [ChatAttachment] = []
        var loadFailed = false

        for item in itemsToProcess {
            if Task.isCancelled { return }
            do {
                if let rawData = try await item.loadTransferable(type: Data.self) {
                    let downsampled = await Task.detached(priority: .userInitiated) {
                        ChatImageDownsampler.downsample(data: rawData)
                    }.value
                    loaded.append(ChatAttachment(kind: .photo(data: downsampled)))
                } else {
                    loadFailed = true
                }
            } catch is CancellationError {
                return
            } catch {
                loadFailed = true
            }
        }

        guard !Task.isCancelled else { return }

        if !loaded.isEmpty {
            pendingAttachments.append(contentsOf: loaded)
        } else if loadFailed {
            attachmentErrorMessage = "Не удалось загрузить выбранное фото"
        }

        selectedPhotoItems = []
    }

    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            let didAccess = url.startAccessingSecurityScopedResource()
            defer {
                if didAccess {
                    url.stopAccessingSecurityScopedResource()
                }
            }

            let fileName = url.lastPathComponent
            let values = try? url.resourceValues(forKeys: [.fileSizeKey])
            let formattedSize = values?.fileSize.map { ChatRoomFormatting.fileSize(Int64($0)) }
            pendingAttachments.append(
                ChatAttachment(kind: .file(name: fileName, fileSize: formattedSize))
            )

        case .failure(let error):
            attachmentErrorMessage = error.localizedDescription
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

#Preview("Небесный акцент") {
    NavigationStack {
        ChatRoomScreen()
    }
    .PreviewAppEnvironment(theme: .dark, primaryColor: .blue)
}
