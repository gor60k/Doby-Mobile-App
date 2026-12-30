import Foundation
import Observation

@MainActor
@Observable
class ViewModel {

    private(set) var actionError: Error?
    private(set) var isLoading = false

    @discardableResult
    func perform(
        _ action: () async throws -> Void
    ) async -> Bool {
        guard !isLoading else { return false }

        isLoading = true
        actionError = nil

        defer {
            isLoading = false
        }

        do {
            try await action()
            return true
        } catch {
            if AppError.isCancellation(error) {
                return false
            }

            actionError = AppError.userFacingError(from: error)
            return false
        }
    }

    func clearActionError() {
        actionError = nil
    }

    func setActionError(_ error: Error) {
        guard !AppError.isCancellation(error) else { return }
        actionError = AppError.userFacingError(from: error)
    }
}
