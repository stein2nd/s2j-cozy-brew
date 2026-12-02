@_spi(S2JFriend) import CozyBrewCore
import Foundation

/// CozyBrew → `slices.brew` merge のオーケストレーション。
final class BrewMaintenanceSnapshotCoordinator: Sendable {
    private let merger: MaintenanceSnapshotMerger
    private let bundleID: String

    /// メンテナンススナップショットマージャとアプリ bundle ID で初期化する
    init(merger: MaintenanceSnapshotMerger = MaintenanceSnapshotMerger(), bundleID: String = "com.s2j.CozyBrew") {
        self.merger = merger
        self.bundleID = bundleID
    }

    /// 更新待ちパッケージ件数と差分をスナップショットへ反映する
    func mergeOutdated(
        outdatedFormulae: Int,
        outdatedCasks: Int,
        outdatedPackageLines: [String],
        previousOutdatedFormulaNames: [String],
        brewVersion: String?
    ) throws {
        let now = Date()
        let currentNames = Set(
            outdatedPackageLines.map { line in
                line.split(separator: "@", maxSplits: 1).first.map(String.init) ?? line
            }
        )
        let previousSet = Set(previousOutdatedFormulaNames)
        try merger.mergeBrewAxis(.outdated, callerBundleID: bundleID) { slice, _ in
            slice.counts.outdatedFormulae = outdatedFormulae
            slice.counts.outdatedCasks = outdatedCasks
            slice.freshness.outdatedAt = now
            slice.brewVersion = brewVersion
            slice.fingerprints.outdated = MaintenanceFingerprints.outdated(packages: outdatedPackageLines)
            slice.delta.outdatedFormulaeAdded = currentNames.subtracting(previousSet).sorted()
            slice.delta.outdatedFormulaeRemoved = previousSet.subtracting(currentNames).sorted()
        }
    }

    /// `brew doctor` の警告件数と指紋をスナップショットへ反映する
    func mergeDoctor(warningTitles: [String], brewVersion: String?) throws {
        let now = Date()
        let count = warningTitles.count
        try merger.mergeBrewAxis(.doctor, callerBundleID: bundleID) { slice, previous in
            slice.counts.doctorWarnings = count
            slice.freshness.doctorAt = now
            slice.brewVersion = brewVersion
            slice.fingerprints.doctor = MaintenanceFingerprints.doctor(warningTitles: warningTitles)
            let prior = previous?.counts.doctorWarnings ?? 0
            slice.delta.doctorWarningsDelta = count - prior
        }
    }

    /// `brew vulns` の集計と差分をスナップショットへ反映する
    func mergeVulns(
        summary: BrewVulnsSummary,
        previousVulnerableFormulaNames: [String],
        complete: Bool,
        vulnsCommand: Bool,
        brewVersion: String?
    ) throws {
        let now = Date()
        let prevSet = Set(previousVulnerableFormulaNames)
        let current = Set(summary.vulnerableFormulaNames)
        try merger.mergeBrewAxis(.vulns, callerBundleID: bundleID) { slice, previous in
            slice.counts.vulnerableFormulaCount = summary.vulnerableFormulaCount
            slice.counts.openVulnerabilityCount = summary.openVulnerabilityCount
            slice.freshness.vulnsAt = now
            slice.complete.vulnsScan = complete
            slice.capabilities.vulnsCommand = vulnsCommand
            slice.brewVersion = brewVersion
            let fingerprintPairs = summary.vulnFingerprintPairs.map { ($0.formula, $0.vulnerabilityID) }
            slice.fingerprints.vulns = MaintenanceFingerprints.vulns(pairs: fingerprintPairs)
            slice.delta.vulnerableFormulaeAdded = current.subtracting(prevSet).sorted()
            slice.delta.vulnerableFormulaeRemoved = prevSet.subtracting(current).sorted()
            let priorOpen = previous?.counts.openVulnerabilityCount ?? 0
            slice.delta.openVulnerabilityCountDelta = summary.openVulnerabilityCount - priorOpen
        }
    }

    /// `brew vulns` が使えない環境である旨をスナップショットへ記録する
    func setVulnsCapabilityUnavailable(brewVersion: String?) throws {
        try merger.mergeBrewAxis(.vulns, callerBundleID: bundleID) { slice, _ in
            slice.capabilities.vulnsCommand = false
            slice.brewVersion = brewVersion
        }
    }
}
