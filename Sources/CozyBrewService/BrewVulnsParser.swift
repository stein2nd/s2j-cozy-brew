import Foundation

public enum BrewVulnsParser {
    /// `brew vulns --json` の stdout から JSON オブジェクト部分だけを取り出す (先頭に進行ログが混ざる場合に備える)。
    public static func jsonPayload(from stdout: String) -> String {
        let trimmed = stdout.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return trimmed }
        if trimmed.first == "{" {
            return trimmed
        }
        guard let start = trimmed.firstIndex(of: "{"), let end = trimmed.lastIndex(of: "}") else {
            return trimmed
        }
        return String(trimmed[start ... end])
    }

    public static func decode(data: Data) throws -> BrewVulnsScanResult {
        let decoder = JSONDecoder()
        return try decoder.decode(BrewVulnsScanResult.self, from: data)
    }

    public static func decode(stdout: String) throws -> BrewVulnsScanResult {
        let payload = jsonPayload(from: stdout)
        guard !payload.isEmpty else {
            throw BrewVulnsParserError.emptyOutput
        }
        guard let data = payload.data(using: .utf8) else {
            throw BrewVulnsParserError.invalidUTF8
        }
        return try decode(data: data)
    }
}

public enum BrewVulnsParserError: Error, Sendable {
    case emptyOutput
    case invalidUTF8
}
