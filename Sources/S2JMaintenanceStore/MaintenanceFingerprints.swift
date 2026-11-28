import CryptoKit
import Foundation

@_spi(S2JFriend) public enum MaintenanceFingerprints {
    public static func sha256Prefixed(_ input: String) -> String {
        let data = Data(input.utf8)
        let digest = SHA256.hash(data: data)
        let hex = digest.map { String(format: "%02x", $0) }.joined()
        return "sha256:\(hex)"
    }

    public static func outdated(packages: [String]) -> String {
        let sorted = packages.sorted()
        return sha256Prefixed(sorted.joined(separator: "\n"))
    }

    public static func doctor(warningTitles: [String]) -> String {
        let sorted = warningTitles.sorted()
        return sha256Prefixed(sorted.joined(separator: "\n"))
    }

    public static func vulns(pairs: [(formula: String, vulnerabilityID: String)]) -> String {
        let sorted = pairs.map { "\($0.formula)\t\($0.vulnerabilityID)" }.sorted()
        return sha256Prefixed(sorted.joined(separator: "\n"))
    }
}
