import Foundation
import Observation
import os

@MainActor
@Observable
final class CityStorage {
    private let actor: CityStorageActor
    private let logService = LogService.shared

    private(set) var cities: [City]?

    init(actor: CityStorageActor) {
        self.actor = actor
    }

    func load() async {
        do {
            let records = try await actor.fetchAll()
            cities = records.map(CityRecordMapper.mapToDomain(from:))
        } catch {
            logService.database.error("Failed to load cached cities: \(error.localizedDescription)")
        }
    }

    func cachedCities() async -> [City]? {
        if let cities, !cities.isEmpty {
            return cities
        }

        await load()

        if let cities, !cities.isEmpty {
            return cities
        }
        return nil
    }

    func save(_ cities: [City]) async throws {
        let records = cities.map(CityRecordMapper.mapToRecord(from:))
        try await actor.replaceAll(records)
        self.cities = cities
    }
}
