import Foundation

/// `brew vulns --json` のスキャン結果全体
public struct BrewVulnsScanResult: Codable, Sendable, Equatable {
    /// Formula ごとの脆弱性所見
    public let findings: [BrewVulnFinding]
    /// スキップされた Formula 名
    public let skippedFormulae: [String]?
    /// スキャンした Formula 数
    public let checked: Int?
    /// スキャンが完了したか
    public let complete: Bool?
    /// 未スキャン Formula と理由
    public let unscannedFormulae: [String: String]?
    /// SBOM が無く outdated の Formula
    public let outdatedWithoutSBOM: [String]?

    enum CodingKeys: String, CodingKey {
        case findings
        case skippedFormulae = "skipped_formulae"
        case checked
        case complete
        case unscannedFormulae = "unscanned_formulae"
        case outdatedWithoutSBOM = "outdated_without_sbom"
    }
}

/// 1 Formula 分の脆弱性スキャン結果
public struct BrewVulnFinding: Codable, Sendable, Equatable, Identifiable {
    /// 一覧の識別子（Formula 名）
    public var id: String {
        formula
    }

    /// Formula 名
    public let formula: String
    /// インストールされているバージョン
    public let version: String?
    /// リリースタグ等
    public let tag: String?
    /// 上流リポジトリ URL
    public let repoURL: String?
    /// 検出された脆弱性一覧
    public let vulnerabilities: [BrewVulnerability]?
    /// パッチ済み脆弱性 ID。Homebrew 7+ では `patched` が ID 文字列列または vulnerability オブジェクト列のどちらにもなる。
    public let patched: [String]?

    enum CodingKeys: String, CodingKey {
        case formula, version, tag
        case repoURL = "repo_url"
        case vulnerabilities, patched
    }

    /// フィールドを明示的に渡して保持する
    public init(
        formula: String,
        version: String? = nil,
        tag: String? = nil,
        repoURL: String? = nil,
        vulnerabilities: [BrewVulnerability]? = nil,
        patched: [String]? = nil
    ) {
        self.formula = formula
        self.version = version
        self.tag = tag
        self.repoURL = repoURL
        self.vulnerabilities = vulnerabilities
        self.patched = patched
    }

    /// Homebrew の混在 JSON 形式からデコードする
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        formula = try container.decode(String.self, forKey: .formula)
        version = try container.decodeIfPresent(String.self, forKey: .version)
        tag = try container.decodeIfPresent(String.self, forKey: .tag)
        repoURL = try container.decodeIfPresent(String.self, forKey: .repoURL)
        vulnerabilities = try container.decodeIfPresent([BrewVulnerability].self, forKey: .vulnerabilities)
        patched = Self.decodePatchedIDs(from: container)
    }

    /// エンコード時も `patched` をそのまま書き出す
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(formula, forKey: .formula)
        try container.encodeIfPresent(version, forKey: .version)
        try container.encodeIfPresent(tag, forKey: .tag)
        try container.encodeIfPresent(repoURL, forKey: .repoURL)
        try container.encodeIfPresent(vulnerabilities, forKey: .vulnerabilities)
        try container.encodeIfPresent(patched, forKey: .patched)
    }

    /// `patched` フィールドを ID 文字列配列に正規化する
    private static func decodePatchedIDs(from container: KeyedDecodingContainer<CodingKeys>) -> [String]? {
        guard container.contains(.patched) else { return nil }
        if let ids = try? container.decode([String].self, forKey: .patched) {
            return ids
        }
        if let records = try? container.decode([BrewVulnerability].self, forKey: .patched) {
            return records.map(\.id)
        }
        return []
    }
}

/// CVE 等 1 件分の脆弱性レコード
public struct BrewVulnerability: Codable, Sendable, Equatable, Identifiable {
    /// 脆弱性 ID（CVE 等）
    public var id: String
    /// 深刻度ラベル
    public let severity: String?
    /// 概要文
    public let summary: String?
    /// 別名 ID
    public let aliases: [String]?
    /// 修正済みバージョン
    public let fixedVersions: [String]?

    enum CodingKeys: String, CodingKey {
        case id, severity, summary, aliases
        case fixedVersions = "fixed_versions"
    }
}
