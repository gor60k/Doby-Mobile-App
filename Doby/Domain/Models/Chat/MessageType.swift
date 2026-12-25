import Foundation

nonisolated enum MessageType: String, CaseIterable, Codable, Hashable, Sendable {
    case audio, video, image, file, text
}
