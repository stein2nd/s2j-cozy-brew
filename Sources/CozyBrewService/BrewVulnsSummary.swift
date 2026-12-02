import Foundation

/// メンテナンス指紋用の (Formula, 脆弱性 ID) ペア
public struct BrewVulnFingerprintPair: Sendable, Equatable {
    /// Formula 名
    public let formula: String
    /// 脆弱性 ID
    public let vulnerabilityID: String

    /// 指紋計算用のペアを保持する
    public init(formula: String, vulnerabilityID: String) {
        self.formula = formula
        self.vulnerabilityID = vulnerabilityID
    }
}

/// UI とスナップショット向けの脆弱性集計
public struct BrewVulnsSummary: Sendable, Equatable {
    /// 未パッチの脆弱性を持つ Formula 数
    public let vulnerableFormulaCount: Int
    /// 未パッチの脆弱性件数合計
    public let openVulnerabilityCount: Int
    /// 脆弱な Formula 名（ソート済み）
    public let vulnerableFormulaNames: [String]
    /// 指紋生成用の (formula, vulnerabilityID) 一覧
    public let vulnFingerprintPairs: [BrewVulnFingerprintPair]

    /// スキャン結果からバッジ用の集計を作る
    public static func make(from result: BrewVulnsScanResult) -> BrewVulnsSummary {
        var formulaNames: [String] = []
        var openCount = 0
        var pairs: [BrewVulnFingerprintPair] = []

        for finding in result.findings {
            let openVulns = openVulnerabilities(in: finding)
            guard !openVulns.isEmpty else { continue }
            formulaNames.append(finding.formula)
            openCount += openVulns.count
            for vuln in openVulns {
                pairs.append(BrewVulnFingerprintPair(formula: finding.formula, vulnerabilityID: vuln.id))
            }
        }

        return BrewVulnsSummary(
            vulnerableFormulaCount: formulaNames.count,
            openVulnerabilityCount: openCount,
            vulnerableFormulaNames: formulaNames.sorted(),
            vulnFingerprintPairs: pairs
        )
    }

    /// パッチ済みを除いた未解決脆弱性一覧を返す
    private static func openVulnerabilities(in finding: BrewVulnFinding) -> [BrewVulnerability] {
        guard let vulns = finding.vulnerabilities, !vulns.isEmpty else { return [] }
        let patchedSet = Set(finding.patched ?? [])
        return vulns.filter { !patchedSet.contains($0.id) }
    }
}
