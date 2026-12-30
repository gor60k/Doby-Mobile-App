import Foundation
import Observation
import os

@MainActor
@Observable
final class CityStorage {
    static let defaultTTL: TimeInterval = 60 * 60 * 24
    private static let lastUpdatedKey = "cityCacheLastUpdatedAt"

    private let actor: CityStorageActor
    private let defaults: UserDefaults?
    private let ttl: TimeInterval
    private let now: () -> Date
    private let logService = LogService.shared

    @ObservationIgnored private var loadTask: Task<Void, Never>?
    private var lastUpdatedAt: Date?

    private(set) var cities: [City]?

    var isCacheExpired: Bool {
        guard let lastUpdatedAt else { return true }
        return now().timeIntervalSince(lastUpdatedAt) >= ttl
    }

    init(
        actor: CityStorageActor,
        defaults: UserDefaults? = .standard,
        ttl: TimeInterval = defaultTTL,
        now: @escaping () -> Date = Date.init
    ) {
        self.actor = actor
        self.defaults = defaults
        self.ttl = ttl
        self.now = now
        self.lastUpdatedAt = defaults?.object(forKey: Self.lastUpdatedKey) as? Date
    }

    func load() async {
        if let existingTask = loadTask {
            await existingTask.value
            return
        }

        let task = Task { [weak self] in
            guard let self else { return }
            do {
                let records = try await self.actor.fetchAll()
                guard !Task.isCancelled else { return }
                self.cities = records.map(CityRecordMapper.mapToDomain(from:))
            } catch is CancellationError {
                return
            } catch {
                self.logService.database.error("Failed to load cached cities: \(error.localizedDescription)")
            }
        }

        loadTask = task
        defer {
            if loadTask == task {
                loadTask = nil
            }
        }
        await task.value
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

    func freshCachedCities() async -> [City]? {
        guard !isCacheExpired else { return nil }
        return await cachedCities()
    }

    func save(_ cities: [City]) async throws {
        loadTask?.cancel()
        loadTask = nil
        let sorted = cities.sorted { $0.name < $1.name }
        let records = sorted.map(CityRecordMapper.mapToRecord(from:))
        try await actor.replaceAll(records)
        self.cities = sorted

        let updatedAt = now()
        self.lastUpdatedAt = updatedAt
        defaults?.set(updatedAt, forKey: Self.lastUpdatedKey)
    }

    func clear() async throws {
        loadTask?.cancel()
        loadTask = nil
        try await actor.deleteAll()
        cities = nil
        lastUpdatedAt = nil
        defaults?.removeObject(forKey: Self.lastUpdatedKey)
    }
}
