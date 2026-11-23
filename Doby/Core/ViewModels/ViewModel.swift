import Foundation
import Observation

@MainActor
@Observable
class ViewModel {

    private(set) var actionError: Error?
    private(set) var isLoading = false

    func perform(
        _ action: () async throws -> Void
    ) async {
        guard !isLoading else { return }

        isLoading = true
        actionError = nil

        defer {
            isLoading = false
        }

        do {
            try await action()
        } catch is CancellationError {
            return
        } catch {
            actionError = (error as? any LocalizedError)
                ?? AppError.from(error)
        }
    }

    func clearActionError() {
        actionError = nil
    }
    
    func setActionError(_ error: Error) {
        actionError = error
    }
}
