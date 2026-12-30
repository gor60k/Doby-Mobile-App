import SwiftUI
import UIKit

struct ChatComposerBar: View {
    @Environment(\.dsPalette) private var palette

    @Binding var text: String
    let pendingAttachments: [ChatAttachment]
    let isFocused: FocusState<Bool>.Binding
    let onPickPhoto: () -> Void
    let onPickFile: () -> Void
    let onRemoveAttachment: (UUID) -> Void
    let onSend: () -> Void
    let onVoiceTap: () -> Void

    private var canSend: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !pendingAttachments.isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(DSColors.borderHairline)
                .frame(height: 0.5)

            if !pendingAttachments.isEmpty {
                ChatAttachmentPreviewStrip(
                    attachments: pendingAttachments,
                    onRemove: onRemoveAttachment
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            HStack(alignment: .bottom, spacing: DSSpacing.xs) {
                attachmentMenuButton
                messageTextField
                trailingActionButton
            }
            .padding(.horizontal, DSSpacing.sm)
            .padding(.vertical, DSSpacing.xs)
        }
        .background {
            ZStack {
                Rectangle().fill(.bar)
                Rectangle().fill(DSColors.bgTabBar)
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .animation(DSMotion.standard, value: pendingAttachments.count)
    }

    // MARK: - Subviews

    private var attachmentMenuButton: some View {
        Menu {
            Button("Фото", systemImage: "photo.on.rectangle", action: onPickPhoto)
            Button("Файл", systemImage: "doc", action: onPickFile)
        } label: {
            ZStack {
                Circle()
                    .fill(DSColors.bgGrouped)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Circle()
                            .stroke(DSColors.borderHairline, lineWidth: 1)
                    )

                Image(systemName: "paperclip")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(DSColors.textSecondary)
            }
            .frame(width: DSSpacing.minTouchTarget, height: DSSpacing.minTouchTarget)
            .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Прикрепить данные")
        .accessibilityHint("Открывает выбор фото или файла")
    }

    private var messageTextField: some View {
        TextField("Сообщение", text: $text, axis: .vertical)
            .dsTextStyle(.body, color: DSColors.textPrimary)
            .lineLimit(1...6)
            .focused(isFocused)
            .padding(.horizontal, DSSpacing.md)
            .padding(.vertical, 10)
            .frame(minHeight: 40)
            .background(
                RoundedRectangle.ds(DSRadius.xl)
                    .fill(DSColors.bgSurface)
            )
            .overlay(
                RoundedRectangle.ds(DSRadius.xl)
                    .stroke(
                        isFocused.wrappedValue ? palette.border : DSColors.borderHairline,
                        lineWidth: 1
                    )
            )
            .frame(minHeight: DSSpacing.minTouchTarget, alignment: .bottom)
            .animation(DSMotion.fast, value: isFocused.wrappedValue)
    }

    private var trailingActionButton: some View {
        Button {
            if canSend {
                onSend()
            } else {
                onVoiceTap()
            }
        } label: {
            ZStack {
                Circle()
                    .fill(canSend ? palette.primary : DSColors.bgGrouped)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Circle()
                            .stroke(
                                canSend ? Color.clear : DSColors.borderHairline,
                                lineWidth: 1
                            )
                    )

                Image(systemName: "arrow.up")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(palette.onPrimary)
                    .opacity(canSend ? 1 : 0)
                    .scaleEffect(canSend ? 1 : 0.65)

                Image(systemName: "mic")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(DSColors.textSecondary)
                    .opacity(canSend ? 0 : 1)
                    .scaleEffect(canSend ? 0.65 : 1)
            }
            .frame(width: DSSpacing.minTouchTarget, height: DSSpacing.minTouchTarget)
            .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(canSend ? "Отправить сообщение" : "Записать голосовое сообщение")
        .accessibilityHint(canSend ? "" : "Запись голосовых сообщений появится позже")
        .animation(DSMotion.fast, value: canSend)
    }
}

// MARK: - Pending Attachments Strip

private struct ChatAttachmentPreviewStrip: View {
    let attachments: [ChatAttachment]
    let onRemove: (UUID) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DSSpacing.xs) {
                ForEach(attachments) { attachment in
                    attachmentItem(attachment)
                }
            }
            .padding(.horizontal, DSSpacing.sm)
            .padding(.top, DSSpacing.sm)
            .padding(.bottom, DSSpacing.xxs)
        }
    }

    @ViewBuilder
    private func attachmentItem(_ attachment: ChatAttachment) -> some View {
        ZStack(alignment: .topTrailing) {
            switch attachment.kind {
            case .photo(let data):
                ChatPendingPhotoThumbnail(data: data)

            case .file(let name, let size):
                ChatPendingFileChip(name: name, size: size)
            }

            Button {
                onRemove(attachment.id)
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(DSColors.textInverse, DSColors.textPrimary)
                    .frame(
                        width: DSSpacing.minTouchTarget,
                        height: DSSpacing.minTouchTarget,
                        alignment: .topTrailing
                    )
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .offset(x: 6, y: -6)
            .accessibilityLabel("Удалить вложение")
        }
    }
}

private struct ChatPendingPhotoThumbnail: View {
    let data: Data

    var body: some View {
        Group {
            if let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    DSColors.bgGrouped
                    Image(systemName: "photo")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(DSColors.textMuted)
                }
            }
        }
        .frame(width: 60, height: 60)
        .clipShape(.rect(cornerRadius: DSRadius.sm, style: .continuous))
        .overlay(
            RoundedRectangle.ds(DSRadius.sm)
                .stroke(DSColors.borderHairline, lineWidth: 1)
        )
    }
}

private struct ChatPendingFileChip: View {
    let name: String
    let size: String?

    var body: some View {
        HStack(spacing: DSSpacing.xs) {
            Image(systemName: "doc.fill")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(DSColors.textSecondary)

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
        .padding(.horizontal, DSSpacing.sm)
        .frame(height: 60)
        .frame(maxWidth: 180, alignment: .leading)
        .background(
            RoundedRectangle.ds(DSRadius.sm)
                .fill(DSColors.bgSurface)
        )
        .overlay(
            RoundedRectangle.ds(DSRadius.sm)
                .stroke(DSColors.borderHairline, lineWidth: 1)
        )
    }
}

#Preview("Пустой и с текстом") {
    @Previewable @State var emptyText = ""
    @Previewable @State var filledText = "Буду ровно в 18:00"
    @Previewable @FocusState var isFocused: Bool

    VStack(spacing: DSSpacing.xl) {
        ChatComposerBar(
            text: $emptyText,
            pendingAttachments: [],
            isFocused: $isFocused,
            onPickPhoto: {},
            onPickFile: {},
            onRemoveAttachment: { _ in },
            onSend: {},
            onVoiceTap: {}
        )

        ChatComposerBar(
            text: $filledText,
            pendingAttachments: [
                ChatAttachment(kind: .file(name: "Памятка_прогулки.pdf", fileSize: "240 КБ"))
            ],
            isFocused: $isFocused,
            onPickPhoto: {},
            onPickFile: {},
            onRemoveAttachment: { _ in },
            onSend: {},
            onVoiceTap: {}
        )
    }
    .dsCanvasBackground()
    .PreviewAppEnvironment()
}
