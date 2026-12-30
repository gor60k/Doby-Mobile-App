import Foundation
import os

nonisolated enum DeepLinkManager {
    private static let logger = LogService.shared.deeplink
    private static let maxIdentifierLength = 128

    static func parse(url: URL) -> DeepLink? {
        let scheme = url.scheme?.lowercased()
        let host = url.host?.lowercased()

        logger.debug("DeepLink parse: scheme=\(scheme ?? "nil", privacy: .public), host=\(host ?? "nil", privacy: .public)")

        guard scheme == "dobydog" else {
            logger.debug("DeepLink rejected: unsupported scheme")
            return nil
        }

        guard let rawPath = URLComponents(url: url, resolvingAgainstBaseURL: false)?.path,
              !rawPath.contains("//") else {
            logger.error("DeepLink rejected: malformed path")
            return nil
        }

        let components = url.pathComponents

        switch host {
        case "profile":
            guard let uuid = singlePathSegment(from: components),
                  isValidProfileIdentifier(uuid) else {
                logger.error("DeepLink rejected: invalid profile identifier")
                return nil
            }

            logger.debug("DeepLink resolved: profile")
            return .profile(uuid)

        default:
            logger.debug("DeepLink rejected: unknown host \(host ?? "nil", privacy: .public)")
            return nil
        }
    }

    private static func singlePathSegment(from components: [String]) -> String? {
        switch components.count {
        case 2 where components[0] == "/":
            return components[1]
        case 3 where components[0] == "/" && components[2] == "/":
            return components[1]
        default:
            return nil
        }
    }

    private static func isValidProfileIdentifier(_ value: String) -> Bool {
        guard !value.isEmpty, value.count <= maxIdentifierLength else { return false }
        return value.unicodeScalars.allSatisfy { scalar in
            (scalar >= "a" && scalar <= "z")
                || (scalar >= "A" && scalar <= "Z")
                || (scalar >= "0" && scalar <= "9")
                || scalar == "-"
                || scalar == "_"
        }
    }
}
