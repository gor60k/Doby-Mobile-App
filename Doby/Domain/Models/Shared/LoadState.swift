enum LoadState<Value> {
    case idle
    case loading
    case loaded(Value)
    case error(Error)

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
