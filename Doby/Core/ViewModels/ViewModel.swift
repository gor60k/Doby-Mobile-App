import Foundation
import Observation

@MainActor
@Observable
class ViewModel {
    var isLoading = false
    var error: Error?
    
    func perform(
        _ action: () async throws -> Void
    ) async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await action()
        } catch is CancellationError {
            return
        } catch {
            self.error = (error as? any LocalizedError) ?? AppError.from(error)
        }
    }
}
