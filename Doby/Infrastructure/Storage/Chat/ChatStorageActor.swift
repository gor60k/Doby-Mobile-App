import Foundation
import GRDB

actor ChatStorageActor {
    private let dbPool: DatabasePool

    init(dbPool: DatabasePool) {
        self.dbPool = dbPool
    }

    func sync(
        chat: ChatRecord,
        participants: [UserRecord],
        messages: [MessageRecord]
    ) async throws {
        try await dbPool.write { db in
            try chat.save(db)

            for participant in participants {
                try participant.save(db)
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
        try await dbPool.write { db in
            try message.save(db)
        }
    }

    nonisolated func observeChats() -> AsyncValueObservation<[ChatRecord]> {
        ValueObservation
            .tracking { db in
                try ChatRecord
                    .order(ChatRecord.Columns.dtCreated.desc)
                    .fetchAll(db)
            }
            .values(in: dbPool)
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
            .values(in: dbPool)
    }

    nonisolated func observeMessages(from chatID: Int64) -> AsyncValueObservation<[MessageRecord]> {
        ValueObservation
            .tracking { db in
                try MessageRecord
                    .filter(MessageRecord.Columns.chatId == chatID)
                    .order(MessageRecord.Columns.dtCreated.asc)
                    .fetchAll(db)
            }
            .values(in: dbPool)
    }
}
