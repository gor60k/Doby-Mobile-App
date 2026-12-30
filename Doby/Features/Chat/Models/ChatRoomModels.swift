import Foundation
import ImageIO
import UIKit

// MARK: - Participant

struct ChatRoomParticipant: Equatable, Sendable {
    let name: String
    let avatarAsset: String
    let isOnline: Bool
    let statusText: String

    static let sitterPreview = ChatRoomParticipant(
        name: "Анна",
        avatarAsset: "MockUserIcon",
        isOnline: true,
        statusText: "в сети"
    )
}

// MARK: - Attachment

struct ChatAttachment: Identifiable, Hashable, Sendable {
    enum Kind: Hashable, Sendable {
        case photo(data: Data)
        case file(name: String, fileSize: String?)
    }

    let id: UUID
    let kind: Kind

    init(id: UUID = UUID(), kind: Kind) {
        self.id = id
        self.kind = kind
    }

    var isPhoto: Bool {
        if case .photo = kind { return true }
        return false
    }

    var accessibilityTitle: String {
        switch kind {
        case .photo:
            return "Фотография"
        case .file(let name, let size):
            if let size {
                return "Файл \(name), \(size)"
            }
            return "Файл \(name)"
        }
    }
}

// MARK: - Message

struct ChatRoomMessage: Identifiable, Equatable, Sendable {
    let id: UUID
    let text: String
    let attachments: [ChatAttachment]
    let isOutgoing: Bool
    let timestamp: Date
    let status: MessageStatus

    init(
        id: UUID = UUID(),
        text: String,
        attachments: [ChatAttachment] = [],
        isOutgoing: Bool,
        timestamp: Date = Date(),
        status: MessageStatus = .read
    ) {
        self.id = id
        self.text = text
        self.attachments = attachments
        self.isOutgoing = isOutgoing
        self.timestamp = timestamp
        self.status = status
    }

    static func previewConversation(now: Date = Date()) -> [ChatRoomMessage] {
        [
            ChatRoomMessage(
                text: "Здравствуйте! Готова взять вашего питомца на вечернюю прогулку.",
                isOutgoing: false,
                timestamp: now.addingTimeInterval(-42 * 60),
                status: .read
            ),
            ChatRoomMessage(
                text: "Подойдёт в 18:00 у входа в парк?",
                isOutgoing: false,
                timestamp: now.addingTimeInterval(-41 * 60),
                status: .read
            ),
            ChatRoomMessage(
                text: "Здравствуйте, Анна. Да, 18:00 отлично подходит.",
                isOutgoing: true,
                timestamp: now.addingTimeInterval(-36 * 60),
                status: .read
            ),
            ChatRoomMessage(
                text: "Возьму с собой поводок и любимые лакомства, скину фото по пути.",
                isOutgoing: true,
                timestamp: now.addingTimeInterval(-35 * 60),
                status: .read
            ),
            ChatRoomMessage(
                text: "Договорились, до встречи в 18:00.",
                isOutgoing: false,
                timestamp: now.addingTimeInterval(-12 * 60),
                status: .read
            )
        ]
    }
}

// MARK: - Grouping

enum ChatMessageGroupPosition: Equatable, Sendable {
    case single
    case first
    case middle
    case last
}

enum ChatMessageGrouping {
    static func shouldShowDateSeparator(
        at index: Int,
        in messages: [ChatRoomMessage],
        calendar: Calendar = .current
    ) -> Bool {
        guard messages.indices.contains(index) else { return false }
        guard index > 0 else { return true }
        return !calendar.isDate(messages[index - 1].timestamp, inSameDayAs: messages[index].timestamp)
    }

    static func groupPosition(
        for index: Int,
        in messages: [ChatRoomMessage],
        calendar: Calendar = .current,
        maxGroupInterval: TimeInterval = 300
    ) -> ChatMessageGroupPosition {
        guard messages.indices.contains(index) else { return .single }

        let current = messages[index]
        let groupedWithPrevious = index > 0
            && belongsToSameGroup(
                earlier: messages[index - 1],
                later: current,
                calendar: calendar,
                maxGroupInterval: maxGroupInterval
            )
        let groupedWithNext = index < messages.count - 1
            && belongsToSameGroup(
                earlier: current,
                later: messages[index + 1],
                calendar: calendar,
                maxGroupInterval: maxGroupInterval
            )

        switch (groupedWithPrevious, groupedWithNext) {
        case (false, false):
            return .single
        case (false, true):
            return .first
        case (true, true):
            return .middle
        case (true, false):
            return .last
        }
    }

    static func topSpacing(for position: ChatMessageGroupPosition) -> CGFloat {
        switch position {
        case .middle, .last:
            return DSSpacing.xxs
        case .single, .first:
            return DSSpacing.sm
        }
    }

    private static func belongsToSameGroup(
        earlier: ChatRoomMessage,
        later: ChatRoomMessage,
        calendar: Calendar,
        maxGroupInterval: TimeInterval
    ) -> Bool {
        guard earlier.isOutgoing == later.isOutgoing else { return false }
        guard calendar.isDate(earlier.timestamp, inSameDayAs: later.timestamp) else { return false }
        return abs(later.timestamp.timeIntervalSince(earlier.timestamp)) <= maxGroupInterval
    }
}

// MARK: - Formatting

enum ChatRoomFormatting {
    private static let ruLocale = Locale(identifier: "ru_RU")

    private static let byteFormatter: ByteCountFormatter = {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter
    }()

    static func messageTime(_ date: Date, calendar: Calendar = .current) -> String {
        let style = Date.VerbatimFormatStyle(
            format: "\(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)):\(minute: .twoDigits)",
            locale: ruLocale,
            timeZone: calendar.timeZone,
            calendar: calendar
        )
        return style.format(date)
    }

    static func dateSeparator(
        _ date: Date,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> String {
        if calendar.isDate(date, inSameDayAs: now) {
            return "Сегодня"
        }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
           calendar.isDate(date, inSameDayAs: yesterday) {
            return "Вчера"
        }
        if calendar.component(.year, from: date) == calendar.component(.year, from: now) {
            let style = Date.VerbatimFormatStyle(
                format: "\(day: .defaultDigits) \(month: .wide)",
                locale: ruLocale,
                timeZone: calendar.timeZone,
                calendar: calendar
            )
            return style.format(date)
        }
        let style = Date.VerbatimFormatStyle(
            format: "\(day: .defaultDigits) \(month: .wide) \(year: .defaultDigits)",
            locale: ruLocale,
            timeZone: calendar.timeZone,
            calendar: calendar
        )
        return style.format(date)
    }

    static func fileSize(_ byteCount: Int64) -> String {
        byteFormatter.string(fromByteCount: byteCount)
    }
}

// MARK: - Image Downsampling

enum ChatImageDownsampler {
    nonisolated static func downsample(data: Data, maxPixelSize: CGFloat = 1280) -> Data {
        let sourceOptions: [CFString: Any] = [kCGImageSourceShouldCache: false]
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions as CFDictionary) else {
            return data
        }

        let thumbnailOptions: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
        ]

        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions as CFDictionary) else {
            return data
        }

        return UIImage(cgImage: cgImage).jpegData(compressionQuality: 0.82) ?? data
    }
}
