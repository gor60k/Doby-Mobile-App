import Foundation
import GRDB

actor CityStorageActor {
    private let dbWriter: any DatabaseWriter

    init(dbWriter: any DatabaseWriter) {
        self.dbWriter = dbWriter
    }

    func fetchAll() async throws -> [CityRecord] {
        try await dbWriter.read { db in
            try CityRecord
                .order(CityRecord.Columns.name.asc)
                .fetchAll(db)
        }
    }

    func replaceAll(_ cities: [CityRecord]) async throws {
        try await dbWriter.write { db in
            let ids = cities.map(\.id)

            try CityRecord
                .filter(!ids.contains(CityRecord.Columns.id))
                .deleteAll(db)

            for city in cities {
                try city.save(db)
            }
        }
    }

    func deleteAll() async throws {
        try await dbWriter.write { db in
            _ = try CityRecord.deleteAll(db)
        }
    }
}
