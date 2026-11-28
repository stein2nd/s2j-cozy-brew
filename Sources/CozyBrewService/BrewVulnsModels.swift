import Foundation

public struct BrewVulnsScanResult: Codable, Sendable, Equatable {
    public let findings: [BrewVulnFinding]
    public let skippedFormulae: [String]?
    public let checked: Int?
    public let complete: Bool?
    public let unscannedFormulae: [String: String]?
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

public struct BrewVulnFinding: Codable, Sendable, Equatable, Identifiable {
    public var id: String {
        formula
    }

    public let formula: String
    public let version: String?
    public let tag: String?
    public let repoURL: String?
    public let vulnerabilities: [BrewVulnerability]?
    /// パッチ済み脆弱性 ID。Homebrew 7+ では `patched` が ID 文字列列または vulnerability オブジェクト列のどちらにもなる。
    public let patched: [String]?

    enum CodingKeys: String, CodingKey {
        case formula, version, tag
        case repoURL = "repo_url"
        case vulnerabilities, patched
    }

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

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        formula = try container.decode(String.self, forKey: .formula)
        version = try container.decodeIfPresent(String.self, forKey: .version)
        tag = try container.decodeIfPresent(String.self, forKey: .tag)
        repoURL = try container.decodeIfPresent(String.self, forKey: .repoURL)
        vulnerabilities = try container.decodeIfPresent([BrewVulnerability].self, forKey: .vulnerabilities)
        patched = Self.decodePatchedIDs(from: container)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(formula, forKey: .formula)
        try container.encodeIfPresent(version, forKey: .version)
        try container.encodeIfPresent(tag, forKey: .tag)
        try container.encodeIfPresent(repoURL, forKey: .repoURL)
        try container.encodeIfPresent(vulnerabilities, forKey: .vulnerabilities)
        try container.encodeIfPresent(patched, forKey: .patched)
    }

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

public struct BrewVulnerability: Codable, Sendable, Equatable, Identifiable {
    public var id: String
    public let severity: String?
    public let summary: String?
    public let aliases: [String]?
    public let fixedVersions: [String]?

    enum CodingKeys: String, CodingKey {
        case id, severity, summary, aliases
        case fixedVersions = "fixed_versions"
    }
}
