import Foundation
import os

nonisolated final class LogService: Sendable {
    static let shared = LogService()

    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.doby.app"

    private init() {}

    // MARK: - Категории логов
    let network = Logger(subsystem: subsystem, category: "network")
    let ui = Logger(subsystem: subsystem, category: "ui")
    let database = Logger(subsystem: subsystem, category: "database")
    let auth = Logger(subsystem: subsystem, category: "auth")
    let deeplink = Logger(subsystem: subsystem, category: "deeplink")
}
