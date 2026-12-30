import Foundation
import GRDB
import os

enum DatabaseManager {
    private static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "com.doby.app",
        category: "database"
    )

    static func makeConfiguration() -> Configuration {
        var config = Configuration()
        config.busyMode = .timeout(5.0)
        return config
    }

    static func defaultDatabaseURL() throws -> URL {
        let appSupport = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )

        let directory = appSupport.appendingPathComponent("Database", isDirectory: true)
        try prepareDatabaseDirectory(directory)

        return directory.appendingPathComponent("app.sqlite")
    }

    /// Создаёт и мигрирует основную кэш-БД.
    /// При повреждении или сбое миграции пересоздаёт файл кэш-БД;
    /// при повторном сбое возвращает in-memory `DatabaseQueue`, исключая краш-луп на старте.
    static func makeDatabase(at customURL: URL? = nil) -> any DatabaseWriter {
        let config = makeConfiguration()

        do {
            let dbURL: URL
            if let customURL {
                try prepareDatabaseDirectory(customURL.deletingLastPathComponent())
                dbURL = customURL
            } else {
                dbURL = try defaultDatabaseURL()
            }

            do {
                return try openAndMigratePool(at: dbURL, configuration: config)
            } catch {
                logger.error(
                    "Database open/migration failed, recreating cache DB: \(error.localizedDescription, privacy: .public)"
                )
                removeDatabaseFiles(at: dbURL)

                do {
                    return try openAndMigratePool(at: dbURL, configuration: config)
                } catch let recoveryError {
                    logger.fault(
                        "Database recreation failed, falling back to in-memory DatabaseQueue: \(recoveryError.localizedDescription, privacy: .public)"
                    )
                    return makeInMemoryFallback(configuration: config)
                }
            }
        } catch {
            logger.fault(
                "Database directory setup failed, falling back to in-memory DatabaseQueue: \(error.localizedDescription, privacy: .public)"
            )
            return makeInMemoryFallback(configuration: config)
        }
    }

    static func makeInMemoryDatabase() throws -> DatabaseQueue {
        let queue = try DatabaseQueue(configuration: makeConfiguration())
        try MigrationsManager.makeMigrator().migrate(queue)
        return queue
    }

    /// Очищает все пользовательские таблицы в единой транзакции, сохраняя справочник `cities`.
    nonisolated static func clearUserData(in dbWriter: any DatabaseWriter) async throws {
        try await dbWriter.write { db in
            try MessageRecord.deleteAll(db)
            try ChatParticipantRecord.deleteAll(db)
            try ChatRecord.deleteAll(db)
            try PetPhotoRecord.deleteAll(db)
            try PetRecord.deleteAll(db)
            try UserPhotoRecord.deleteAll(db)
            try UserRecord.deleteAll(db)
        }
    }

    // MARK: - Private

    private static func openAndMigratePool(
        at url: URL,
        configuration: Configuration
    ) throws -> DatabasePool {
        let pool = try DatabasePool(path: url.path, configuration: configuration)
        try MigrationsManager.makeMigrator().migrate(pool)
        applyFileAttributes(to: url)
        return pool
    }

    private static func prepareDatabaseDirectory(_ directory: URL) throws {
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true,
            attributes: [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication]
        )
        applyFileAttributes(to: directory)
    }

    private static func applyFileAttributes(to url: URL) {
        var mutableURL = url
        var resourceValues = URLResourceValues()
        resourceValues.isExcludedFromBackup = true

        do {
            try mutableURL.setResourceValues(resourceValues)
        } catch {
            logger.error(
                "Failed to exclude database path from iCloud backup: \(error.localizedDescription, privacy: .public)"
            )
        }

        do {
            try FileManager.default.setAttributes(
                [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication],
                ofItemAtPath: url.path
            )
        } catch {
            logger.error(
                "Failed to apply file protection to database path: \(error.localizedDescription, privacy: .public)"
            )
        }
    }

    private static func removeDatabaseFiles(at dbURL: URL) {
        let paths = [
            dbURL.path,
            dbURL.path + "-wal",
            dbURL.path + "-shm"
        ]

        for path in paths where FileManager.default.fileExists(atPath: path) {
            do {
                try FileManager.default.removeItem(atPath: path)
            } catch {
                logger.error(
                    "Failed to remove corrupted database file: \(error.localizedDescription, privacy: .public)"
                )
            }
        }
    }

    private static func makeInMemoryFallback(configuration: Configuration) -> DatabaseQueue {
        do {
            let queue = try DatabaseQueue(configuration: configuration)
            try MigrationsManager.makeMigrator().migrate(queue)
            return queue
        } catch {
            preconditionFailure("Unable to initialize in-memory DatabaseQueue: \(error)")
        }
    }
}
