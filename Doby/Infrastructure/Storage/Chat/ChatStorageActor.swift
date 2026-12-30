import Foundation
import GRDB

actor ChatStorageActor {
    private let dbWriter: any DatabaseWriter

    init(dbWriter: any DatabaseWriter) {
        self.dbWriter = dbWriter
    }

    func sync(
        chat: ChatRecord,
        participants: [UserRecord],
        messages: [MessageRecord]
    ) async throws {
        try await dbWriter.write { db in
            try chat.save(db)

            for participant in participants {
                if var existing = try UserRecord.fetchOne(db, key: participant.uuid) {
                    if !participant.username.isEmpty {
                        existing.username = participant.username
                    }
                    if let firstName = participant.firstName {
                        existing.firstName = firstName
                    }
                    if let lastName = participant.lastName {
                        existing.lastName = lastName
                    }
                    if let patronymic = participant.patronymic {
                        existing.patronymic = patronymic
                    }
                    if let phone = participant.phone {
                        existing.phone = phone
                    }
                    if let cityId = participant.cityId {
                        existing.cityId = cityId
                    }
                    if let bio = participant.bio {
                        existing.bio = bio
                    }
                    try existing.save(db)
                } else {
                    try participant.save(db)
                }
            }

            let participantUUIDs = participants.map(\.uuid)
            try ChatParticipantRecord
                .filter(ChatParticipantRecord.Columns.chatId == chat.id)
                .filter(!participantUUIDs.contains(ChatParticipantRecord.Columns.userUUID))
                .deleteAll(db)

            for uuid in participantUUIDs {
                let link = ChatParticipantRecord(chatId: chat.id, userUUID: uuid)
                try link.save(db)
            }

            for message in messages {
                try message.save(db)
            }
        }
    }

    func saveMessage(_ message: MessageRecord) async throws {
        try await dbWriter.write { db in
            try message.save(db)
        }
    }

    func deleteAll() async throws {
        try await dbWriter.write { db in
            try MessageRecord.deleteAll(db)
            try ChatParticipantRecord.deleteAll(db)
            try ChatRecord.deleteAll(db)
        }
    }

    nonisolated func observeChats() -> AsyncValueObservation<[ChatRecord]> {
        ValueObservation
            .tracking { db in
                try ChatRecord
                    .order(ChatRecord.Columns.dtCreated.desc)
                    .fetchAll(db)
            }
            .values(in: dbWriter)
    }

    nonisolated func observeParticipants(from chatID: Int64) -> AsyncValueObservation<[UserRecord]> {
        ValueObservation
            .tracking { db in
                let participantUUIDs = try ChatParticipantRecord
                    .filter(ChatParticipantRecord.Columns.chatId == chatID)
                    .fetchAll(db)
                    .map(\.userUUID)

                guard !participantUUIDs.isEmpty else { return [] }

                return try UserRecord
                    .filter(participantUUIDs.contains(UserRecord.Columns.uuid))
                    .fetchAll(db)
            }
            .values(in: dbWriter)
    }

    nonisolated func observeMessages(from chatID: Int64) -> AsyncValueObservation<[MessageRecord]> {
        ValueObservation
            .tracking { db in
                try MessageRecord
                    .filter(MessageRecord.Columns.chatId == chatID)
                    .order(MessageRecord.Columns.dtCreated.asc)
                    .fetchAll(db)
            }
            .values(in: dbWriter)
    }
}
