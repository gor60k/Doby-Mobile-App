import Foundation
import Observation

@Observable
final class PrimaryTagsViewModel {
    let type: TagType
    let placeholder: String

    var input: String = "" {
        didSet {
            if showDuplicateHint, input != oldValue {
                showDuplicateHint = false
            }
        }
    }
    var tags: [String] = []
    var showDuplicateHint: Bool = false
    var duplicateAttemptCount: Int = 0

    init(
        type: TagType,
        placeholder: String,
        tags: [String] = []
    ) {
        self.type = type
        self.placeholder = placeholder
        self.tags = tags
    }

    var isAddButtonDisabled: Bool {
        trimmedInput.isEmpty
    }

    @discardableResult
    func addTag() -> Bool {
        let value = trimmedInput
        guard !value.isEmpty else { return false }

        let isDuplicate = tags.contains {
            $0.localizedCaseInsensitiveCompare(value) == .orderedSame
        }
        guard !isDuplicate else {
            showDuplicateHint = true
            duplicateAttemptCount += 1
            return false
        }

        tags.append(value)
        input = ""
        showDuplicateHint = false
        return true
    }

    func removeTag(_ tag: String) {
        tags.removeAll { $0 == tag }
        if showDuplicateHint {
            let value = trimmedInput
            let stillDuplicate = !value.isEmpty && tags.contains {
                $0.localizedCaseInsensitiveCompare(value) == .orderedSame
            }
            if !stillDuplicate {
                showDuplicateHint = false
            }
        }
    }

    private var trimmedInput: String {
        input.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
