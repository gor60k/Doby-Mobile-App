import SwiftUI
import UIKit

struct ChatMessageBubbleView: View {
    @Environment(\.dsPalette) private var palette

    let message: ChatRoomMessage
    let groupPosition: ChatMessageGroupPosition

    private var photoAttachments: [ChatAttachment] {
        message.attachments.filter(\.isPhoto)
    }

    private var fileAttachments: [ChatAttachment] {
        message.attachments.filter { !$0.isPhoto }
    }

    private var bubbleShape: UnevenRoundedRectangle {
        let standard = DSRadius.lg
        let grouped = DSRadius.xs
        let tail = DSRadius.xxs

        let senderTop: CGFloat = switch groupPosition {
        case .single, .first: standard
        case .middle, .last: grouped
        }

        let senderBottom: CGFloat = switch groupPosition {
        case .single, .last: tail
        case .first, .middle: grouped
        }

        if message.isOutgoing {
            return UnevenRoundedRectangle(
                topLeadingRadius: standard,
                bottomLeadingRadius: standard,
                bottomTrailingRadius: senderBottom,
                topTrailingRadius: senderTop,
                style: .continuous
            )
        } else {
            return UnevenRoundedRectangle(
                topLeadingRadius: senderTop,
                bottomLeadingRadius: senderBottom,
                bottomTrailingRadius: standard,
                topTrailingRadius: standard,
                style: .continuous
            )
        }
    }

    private var formattedTime: String {
        ChatRoomFormatting.messageTime(message.timestamp)
    }

    private var accessibilityDescription: String {
        var parts: [String] = [message.isOutgoing ? "Вы" : "Собеседник"]
        if !message.text.isEmpty {
            parts.append(message.text)
        }
        if !message.attachments.isEmpty {
            let titles = message.attachments.map(\.accessibilityTitle).joined(separator: ", ")
            parts.append(titles)
        }
        parts.append(formattedTime)
        return parts.joined(separator: ". ")
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            if message.isOutgoing {
                Spacer(minLength: 56)
            }

            bubbleContent
                .background(
                    bubbleShape
                        .fill(message.isOutgoing ? palette.soft : DSColors.bgSurface)
                )
                .overlay(
                    bubbleShape
                        .stroke(
                            message.isOutgoing ? palette.border : DSColors.borderHairline,
                            lineWidth: 1
                        )
                )
                .modifier(IncomingBubbleShadowModifier(isIncoming: !message.isOutgoing))
                .contextMenu {
                    if !message.text.isEmpty {
                        Button("Скопировать", systemImage: "doc.on.doc") {
                            UIPasteboard.general.string = message.text
                        }
                    }
                }

            if !message.isOutgoing {
                Spacer(minLength: 56)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityDescription)
    }

    // MARK: - Bubble Content

    private var hasAttachments: Bool {
        !photoAttachments.isEmpty || !fileAttachments.isEmpty
    }

    private var bubbleContent: some View {
        VStack(alignment: .trailing, spacing: DSSpacing.xxs) {
            if hasAttachments {
                VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                    if !photoAttachments.isEmpty {
                        photoAttachmentsView
                    }

                    if !fileAttachments.isEmpty {
                        fileAttachmentsView
                    }

                    if !message.text.isEmpty {
                        Text(message.text)
                            .dsTextStyle(.body, color: DSColors.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.leading)
                    }
                }

                metadataRow
            } else if !message.text.isEmpty {
                if !message.text.contains("\n") {
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .bottom, spacing: DSSpacing.xs) {
                            Text(message.text)
                                .dsTextStyle(.body, color: DSColors.textPrimary)
                                .fixedSize(horizontal: true, vertical: false)

                            metadataRow
                        }

                        VStack(alignment: .trailing, spacing: DSSpacing.xxs) {
                            Text(message.text)
                                .dsTextStyle(.body, color: DSColors.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                                .multilineTextAlignment(.leading)
                                .frame(minWidth: 52, alignment: .leading)

                            metadataRow
                        }
                    }
                } else {
                    Text(message.text)
                        .dsTextStyle(.body, color: DSColors.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                        .frame(minWidth: 52, alignment: .leading)

                    metadataRow
                }
            } else {
                metadataRow
            }
        }
        .padding(.horizontal, DSSpacing.sm)
        .padding(.top, photoAttachments.isEmpty ? DSSpacing.xs : DSSpacing.xxs)
        .padding(.bottom, DSSpacing.xs)
    }

    @ViewBuilder
    private var photoAttachmentsView: some View {
        let innerRadius = DSRadius.nested(outer: DSRadius.lg, padding: DSSpacing.xxs)

        if photoAttachments.count == 1, case .photo(let data) = photoAttachments[0].kind {
            ChatAttachmentPhotoImage(data: data)
                .frame(maxWidth: 240, maxHeight: 240)
                .clipShape(.rect(cornerRadius: innerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle.ds(innerRadius)
                        .stroke(DSColors.borderHairline, lineWidth: 0.5)
                )
                .padding(.top, DSSpacing.xxs)
        } else {
            let columns = [
                GridItem(.flexible(), spacing: DSSpacing.xxs),
                GridItem(.flexible(), spacing: DSSpacing.xxs)
            ]
            LazyVGrid(columns: columns, spacing: DSSpacing.xxs) {
                ForEach(photoAttachments) { attachment in
                    if case .photo(let data) = attachment.kind {
                        ChatAttachmentPhotoImage(data: data)
                            .frame(height: 112)
                            .frame(maxWidth: .infinity)
                            .clipShape(.rect(cornerRadius: DSRadius.xs, style: .continuous))
                            .overlay(
                                RoundedRectangle.ds(DSRadius.xs)
                                    .stroke(DSColors.borderHairline, lineWidth: 0.5)
                            )
                    }
                }
            }
            .frame(maxWidth: 240)
            .padding(.top, DSSpacing.xxs)
        }
    }

    private var fileAttachmentsView: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            ForEach(fileAttachments) { attachment in
                if case .file(let name, let size) = attachment.kind {
                    HStack(spacing: DSSpacing.xs) {
                        Image(systemName: "doc.fill")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(DSColors.textSecondary)
                            .frame(width: 32, height: 32)
                            .background(
                                RoundedRectangle.ds(DSRadius.xs)
                                    .fill(DSColors.bgSurface)
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            Text(name)
                                .dsTextStyle(.footnote, color: DSColors.textPrimary)
                                .lineLimit(1)

                            if let size {
                                Text(size)
                                    .dsTextStyle(.caption1, color: DSColors.textMuted)
                                    .monospacedDigit()
                            }
                        }
                    }
                    .padding(DSSpacing.xs)
                    .frame(maxWidth: 240, alignment: .leading)
                    .background(
                        RoundedRectangle.ds(DSRadius.sm)
                            .fill(DSColors.bgGrouped)
                    )
                    .overlay(
                        RoundedRectangle.ds(DSRadius.sm)
                            .stroke(DSColors.borderHairline, lineWidth: 0.5)
                    )
                }
            }
        }
        .padding(.top, DSSpacing.xxs)
    }

    private var metadataRow: some View {
        HStack(spacing: DSSpacing.xxs) {
            Text(formattedTime)
                .dsTextStyle(.caption1, color: DSColors.textMuted)
                .monospacedDigit()

            if message.isOutgoing {
                MessageDeliveryStatusView(status: message.status, readColor: palette.ink)
            }
        }
    }
}

// MARK: - Helpers

private struct IncomingBubbleShadowModifier: ViewModifier {
    let isIncoming: Bool

    func body(content: Content) -> some View {
        if isIncoming {
            content.dsShadow(.subtle)
        } else {
            content
        }
    }
}

private struct MessageDeliveryStatusView: View {
    let status: MessageStatus
    let readColor: Color

    var body: some View {
        switch status {
        case .sending:
            Image(systemName: "clock")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(DSColors.textMuted)

        case .sent:
            Image(systemName: "checkmark")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(DSColors.textMuted)

        case .delivered:
            doubleCheckmark(color: DSColors.textMuted)

        case .read:
            doubleCheckmark(color: readColor)

        case .failed:
            Image(systemName: "exclamationmark.circle")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(DSColors.danger)
        }
    }

    private func doubleCheckmark(color: Color) -> some View {
        HStack(spacing: -5) {
            Image(systemName: "checkmark")
            Image(systemName: "checkmark")
        }
        .font(.system(size: 10, weight: .semibold))
        .foregroundStyle(color)
    }
}

private struct ChatAttachmentPhotoImage: View {
    let data: Data

    var body: some View {
        if let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                DSColors.bgGrouped
                Image(systemName: "photo")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(DSColors.textMuted)
            }
            .frame(width: 160, height: 120)
        }
    }
}

#Preview("Пузыри") {
    let messages = ChatRoomMessage.previewConversation()
    VStack(spacing: 0) {
        ForEach(Array(messages.enumerated()), id: \.element.id) { index, message in
            let position = ChatMessageGrouping.groupPosition(for: index, in: messages)
            ChatMessageBubbleView(message: message, groupPosition: position)
                .padding(.top, ChatMessageGrouping.topSpacing(for: position))
        }
    }
    .padding(DSSpacing.screenHorizontal)
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
