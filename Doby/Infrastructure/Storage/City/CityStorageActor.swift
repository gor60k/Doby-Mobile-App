import Foundation
import GRDB

actor CityStorageActor {
    private let dbPool: DatabasePool

    init(dbPool: DatabasePool) {
        self.dbPool = dbPool
    }

    func fetchAll() async throws -> [CityRecord] {
        try await dbPool.read { db in
            try CityRecord
                .order(CityRecord.Columns.name.asc)
                .fetchAll(db)
        }
    }

    func replaceAll(_ cities: [CityRecord]) async throws {
        try await dbPool.write { db in
            let ids = cities.map(\.id)

            try CityRecord
                .filter(!ids.contains(CityRecord.Columns.id))
                .deleteAll(db)

            for city in cities {
                try city.save(db)
            }
        }
    }
}
