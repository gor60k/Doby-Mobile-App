import Foundation
import os

final class DeepLinkManager {
    private static let logger = LogService.shared.ui

    static func parse(url: URL) -> DeepLink? {
        logger.debug("DeepLink parse: scheme=\(url.scheme ?? "nil", privacy: .public), host=\(url.host ?? "nil", privacy: .public)")

        guard url.scheme == "dobydog" else {
            logger.debug("DeepLink rejected: unsupported scheme")
            return nil
        }

        let host = url.host
        let components = url.pathComponents

        switch host {
        case "profile":
            guard components.count >= 2, !components[1].isEmpty else {
                logger.error("DeepLink rejected: profile uuid missing")
                return nil
            }

            let uuid = components[1]
            logger.debug("DeepLink resolved: profile")

            return .profile(uuid)

        default:
            logger.debug("DeepLink rejected: unknown host \(host ?? "nil", privacy: .public)")
            return nil
        }
    }
}
