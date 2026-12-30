nonisolated enum LoadPhase: Equatable, Sendable {
    case idle
    case loading
    case loaded
    case error
}

enum LoadState<Value> {
    case idle
    case loading
    case loaded(Value)
    case error(Error)

    var phase: LoadPhase {
        switch self {
        case .idle:
            return .idle
        case .loading:
            return .loading
        case .loaded:
            return .loaded
        case .error:
            return .error
        }
    }

    var value: Value? {
        guard case .loaded(let value) = self else {
            return nil
        }

        return value
    }

    var isLoading: Bool {
        guard case .loading = self else {
            return false
        }

        return true
    }

    var error: Error? {
        guard case .error(let error) = self else {
            return nil
        }

        return error
    }
}
