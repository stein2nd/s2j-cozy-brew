import Foundation

/// `brew vulns --json` 出力の取り込みとデコード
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

    /// バイト列を `BrewVulnsScanResult` にデコードする
    public static func decode(data: Data) throws -> BrewVulnsScanResult {
        let decoder = JSONDecoder()
        return try decoder.decode(BrewVulnsScanResult.self, from: data)
    }

    /// 標準出力文字列から JSON を切り出してデコードする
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

/// 脆弱性 JSON パース時のエラー
public enum BrewVulnsParserError: Error, Sendable {
    /// 出力が空
    case emptyOutput
    /// UTF-8 に変換できない
    case invalidUTF8
}
