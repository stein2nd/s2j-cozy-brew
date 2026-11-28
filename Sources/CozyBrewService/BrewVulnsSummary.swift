import Foundation

public struct BrewVulnFingerprintPair: Sendable, Equatable {
    public let formula: String
    public let vulnerabilityID: String

    public init(formula: String, vulnerabilityID: String) {
        self.formula = formula
        self.vulnerabilityID = vulnerabilityID
    }
}

public struct BrewVulnsSummary: Sendable, Equatable {
    public let vulnerableFormulaCount: Int
    public let openVulnerabilityCount: Int
    public let vulnerableFormulaNames: [String]
    public let vulnFingerprintPairs: [BrewVulnFingerprintPair]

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

    private static func openVulnerabilities(in finding: BrewVulnFinding) -> [BrewVulnerability] {
        guard let vulns = finding.vulnerabilities, !vulns.isEmpty else { return [] }
        let patchedSet = Set(finding.patched ?? [])
        return vulns.filter { !patchedSet.contains($0.id) }
    }
}
