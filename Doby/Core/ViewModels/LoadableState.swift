import Foundation
import Observation

@MainActor
@Observable
final class LoadableState<Value> {

    // MARK: - State

    private(set) var state: LoadState<Value> = .idle
    private(set) var isStale = false
    private(set) var isRefreshing = false
    private(set) var staleError: Error?
    private var loadGeneration: UInt64 = 0

    var phase: LoadPhase {
        state.phase
    }

    var content: Value? {
        state.value
    }

    var isLoaded: Bool {
        content != nil
    }

    // MARK: - Loading

    func load(
        cached: (() async -> Value?)? = nil,
        fetch: () async throws -> Value
    ) async {
        loadGeneration &+= 1
        let generation = loadGeneration
        let previous = state

        // 1. Показываем кэш, если данных ещё нет
        if !isLoaded {
            if let cached,
               let cachedValue = await cached() {
                guard generation == loadGeneration else { return }
                state = .loaded(cachedValue)
            } else {
                guard generation == loadGeneration else { return }
                state = .loading
            }
        }

        if isLoaded {
            isRefreshing = true
        }
        defer {
            if generation == loadGeneration {
                isRefreshing = false
            }
        }

        // 2. Получаем актуальные данные
        do {
            let value = try await fetch()

            try Task.checkCancellation()
            guard generation == loadGeneration else { return }

            state = .loaded(value)
            isStale = false
            staleError = nil
        } catch {
            guard generation == loadGeneration else { return }

            if AppError.isCancellation(error) {
                if !isLoaded {
                    if case .loading = previous {
                        state = .idle
                    } else {
                        state = previous
                    }
                }
                return
            }

            let userError = AppError.userFacingError(from: error)
            if isLoaded {
                isStale = true
                staleError = userError
            } else {
                state = .error(userError)
                staleError = nil
            }
        }
    }

    // MARK: - State Updates

    func update(_ value: Value) {
        state = .loaded(value)
        isStale = false
        staleError = nil
    }

    func setError(_ error: Error) {
        state = .error(AppError.userFacingError(from: error))
        isStale = false
        staleError = nil
    }

    func reset() {
        loadGeneration &+= 1
        state = .idle
        isStale = false
        isRefreshing = false
        staleError = nil
    }
}
