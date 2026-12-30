import Foundation
import Testing
@testable import Doby

@Suite("ChatRoom grouping & formatting")
struct ChatRoomGroupingTests {
    private var fixedCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        return calendar
    }

    private func makeDate(year: Int, month: Int, day: Int, hour: Int, minute: Int) -> Date {
        let components = DateComponents(
            timeZone: TimeZone(secondsFromGMT: 0),
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute
        )
        return fixedCalendar.date(from: components) ?? Date()
    }

    @Test func groupsConsecutiveMessagesFromSameSenderWithinInterval() {
        let t0 = makeDate(year: 2026, month: 12, day: 29, hour: 17, minute: 0)
        let messages = [
            ChatRoomMessage(text: "Первое", isOutgoing: false, timestamp: t0),
            ChatRoomMessage(text: "Второе", isOutgoing: false, timestamp: t0.addingTimeInterval(60)),
            ChatRoomMessage(text: "Третье", isOutgoing: false, timestamp: t0.addingTimeInterval(120)),
            ChatRoomMessage(text: "Ответ", isOutgoing: true, timestamp: t0.addingTimeInterval(150))
        ]

        #expect(ChatMessageGrouping.groupPosition(for: 0, in: messages, calendar: fixedCalendar) == .first)
        #expect(ChatMessageGrouping.groupPosition(for: 1, in: messages, calendar: fixedCalendar) == .middle)
        #expect(ChatMessageGrouping.groupPosition(for: 2, in: messages, calendar: fixedCalendar) == .last)
        #expect(ChatMessageGrouping.groupPosition(for: 3, in: messages, calendar: fixedCalendar) == .single)
    }

    @Test func splitsGroupWhenTimeGapExceedsThresholdOrDayChanges() {
        let day1 = makeDate(year: 2026, month: 12, day: 28, hour: 23, minute: 58)
        let day2 = makeDate(year: 2026, month: 12, day: 29, hour: 0, minute: 1)
        let laterSameDay = makeDate(year: 2026, month: 12, day: 29, hour: 0, minute: 20)

        let messages = [
            ChatRoomMessage(text: "Вчера поздно", isOutgoing: true, timestamp: day1),
            ChatRoomMessage(text: "Сегодня рано", isOutgoing: true, timestamp: day2),
            ChatRoomMessage(text: "Через 19 минут", isOutgoing: true, timestamp: laterSameDay)
        ]

        #expect(ChatMessageGrouping.shouldShowDateSeparator(at: 0, in: messages, calendar: fixedCalendar))
        #expect(ChatMessageGrouping.shouldShowDateSeparator(at: 1, in: messages, calendar: fixedCalendar))
        #expect(!ChatMessageGrouping.shouldShowDateSeparator(at: 2, in: messages, calendar: fixedCalendar))

        #expect(ChatMessageGrouping.groupPosition(for: 0, in: messages, calendar: fixedCalendar) == .single)
        #expect(ChatMessageGrouping.groupPosition(for: 1, in: messages, calendar: fixedCalendar) == .single)
        #expect(ChatMessageGrouping.groupPosition(for: 2, in: messages, calendar: fixedCalendar) == .single)
    }

    @Test func formatsDateSeparatorsForTodayYesterdayAndEarlierDates() {
        let now = makeDate(year: 2026, month: 12, day: 29, hour: 15, minute: 0)
        let yesterday = makeDate(year: 2026, month: 12, day: 28, hour: 12, minute: 0)
        let earlierThisYear = makeDate(year: 2026, month: 5, day: 10, hour: 10, minute: 0)
        let previousYear = makeDate(year: 2025, month: 11, day: 4, hour: 10, minute: 0)

        #expect(ChatRoomFormatting.dateSeparator(now, now: now, calendar: fixedCalendar) == "Сегодня")
        #expect(ChatRoomFormatting.dateSeparator(yesterday, now: now, calendar: fixedCalendar) == "Вчера")
        #expect(ChatRoomFormatting.dateSeparator(earlierThisYear, now: now, calendar: fixedCalendar) == "10 мая")
        #expect(ChatRoomFormatting.dateSeparator(previousYear, now: now, calendar: fixedCalendar) == "4 ноября 2025")
    }
}
