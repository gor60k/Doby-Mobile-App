
import Foundation
import Observation

@MainActor
@Observable
final class LoadableState<Value> {

    // MARK: - State

    private(set) var state: LoadState<Value> = .idle
    private(set) var isStale = false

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

        let previous = state

        // 1. Показываем кэш, если данных ещё нет

        if !isLoaded {
            if let cached,
               let cachedValue = await cached() {

                state = .loaded(cachedValue)

            } else {
                state = .loading
            }
        }

        // 2. Получаем актуальные данные

        do {
            let value = try await fetch()

            try Task.checkCancellation()

            state = .loaded(value)
            isStale = false

        } catch is CancellationError {

            if !isLoaded {
                state = previous
            }

        } catch {

            if isLoaded {
                isStale = true
            } else {
                state = .error(error)
            }
        }
    }

    // MARK: - State Updates

    func update(_ value: Value) {
        state = .loaded(value)
    }

    func reset() {
        state = .idle
        isStale = false
    }
}

