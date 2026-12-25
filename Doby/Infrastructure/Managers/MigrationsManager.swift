import Foundation
import GRDB

enum MigrationsManager {
    static func makeMigrator() -> DatabaseMigrator {
        var migrator = DatabaseMigrator()

        // MARK: - Миграции пользователя
        registerUserMigrations(in: &migrator)
        registerUserPhotoMigrations(in: &migrator)

        // MARK: - Миграции питомца
        registerPetMigrations(in: &migrator)
        registerPetPhotoMigrations(in: &migrator)

        // MARK: - Миграции городов
        registerCityMigrations(in: &migrator)

        // MARK: - Миграции для чата
        registerChatMigrations(in: &migrator)
        registerChatParticipantMigrations(in: &migrator)

        // MARK: - Миграции для сообщений
        registerMessageMigrations(in: &migrator)

        // MARK: - Исправление схемы чатов/сообщений и индексов
        registerSchemaFixesMigration(in: &migrator)

        return migrator
    }

    private static func registerSchemaFixesMigration(in migrator: inout DatabaseMigrator) {
        migrator.registerMigration("v5_fix_chat_schema_and_indexes") { db in
            // Убираем некорректный city_id = 0 из ранее сохранённых профилей
            try db.execute(
                sql: """
                UPDATE \(UserRecord.databaseTableName)
                SET city_id = NULL
                WHERE city_id = 0
                  AND NOT EXISTS (SELECT 1 FROM \(CityRecord.databaseTableName) WHERE id = 0)
                """
            )

            // Индекс для быстрого чтения фото пользователя
            try db.create(
                index: "idx_user_photos_user_uuid",
                on: UserPhotoRecord.databaseTableName,
                columns: ["user_uuid"],
                ifNotExists: true
            )

            // Пересоздаём таблицы чатов с корректной схемой (без битого FK на bookings и с полным набором колонок messages)
            if try db.tableExists(MessageRecord.databaseTableName) {
                try db.drop(table: MessageRecord.databaseTableName)
            }
            if try db.tableExists(ChatParticipantRecord.databaseTableName) {
                try db.drop(table: ChatParticipantRecord.databaseTableName)
            }
            if try db.tableExists(ChatRecord.databaseTableName) {
                try db.drop(table: ChatRecord.databaseTableName)
            }

            try db.create(table: ChatRecord.databaseTableName) { t in
                t.column("id", .integer).primaryKey()
                t.column("booking", .integer).unique()
                t.column("dtCreated", .datetime).notNull()
                t.column("isPinned", .boolean).notNull().defaults(to: false)
            }

            try db.create(table: ChatParticipantRecord.databaseTableName) { t in
                t.column("chatId", .integer)
                    .notNull()
                    .references(ChatRecord.databaseTableName, column: "id", onDelete: .cascade)
                t.column("userUUID", .text)
                    .notNull()
                    .indexed()
                    .references(UserRecord.databaseTableName, column: "uuid", onDelete: .cascade)
                t.primaryKey(["chatId", "userUUID"])
            }

            try db.create(table: MessageRecord.databaseTableName) { t in
                t.column("id", .integer).primaryKey()
                t.column("chatId", .integer)
                    .notNull()
                    .references(ChatRecord.databaseTableName, column: "id", onDelete: .cascade)
                t.column("senderUUID", .text)
                    .notNull()
                    .references(UserRecord.databaseTableName, column: "uuid", onDelete: .cascade)
                t.column("text", .text).notNull()
                t.column("originalFileName", .text)
                t.column("messageType", .text).notNull()
                t.column("isRead", .boolean).notNull().defaults(to: false)
                t.column("dtCreated", .datetime).notNull()
                t.column("mediaURL", .text)
                t.column("isPinned", .boolean).notNull().defaults(to: false)
            }

            try db.create(
                index: "idx_messages_chat_created",
                on: MessageRecord.databaseTableName,
                columns: ["chatId", "dtCreated"],
                ifNotExists: true
            )
        }
    }
}
