@testable import CozyBrewService
import Foundation
@_spi(S2JFriend) import S2JMaintenanceStore
import XCTest

final class BrewVulnsSnapshotGoldenTests: XCTestCase {
    func testSummaryCountsMatchMergedSnapshot() throws {
        let url = try fixtureURL(name: "brew-vulns-single-cve.json")
        let data = try Data(contentsOf: url)
        let scan = try BrewVulnsParser.decode(data: data)
        let summary = BrewVulnsSummary.make(from: scan)

        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("cozybrew-vulns-golden-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        setenv("S2J_MAINTENANCE_STORE_ROOT", root.path, 1)
        defer { unsetenv("S2J_MAINTENANCE_STORE_ROOT") }

        let coordinator = BrewMaintenanceSnapshotCoordinator()
        try coordinator.mergeVulns(
            summary: summary,
            previousVulnerableFormulaNames: [],
            complete: scan.complete ?? true,
            vulnsCommand: true,
            brewVersion: "Homebrew 4.0.0"
        )

        let snapshot = try XCTUnwrap(try MaintenanceSnapshotReader.load())
        let brew = try XCTUnwrap(snapshot.slices.brew)

        XCTAssertEqual(brew.counts.vulnerableFormulaCount, summary.vulnerableFormulaCount)
        XCTAssertEqual(brew.counts.openVulnerabilityCount, summary.openVulnerabilityCount)
        XCTAssertEqual(brew.counts.vulnerableFormulaCount, 1)
        XCTAssertEqual(brew.counts.openVulnerabilityCount, 1)
    }

    private func fixtureURL(name: String) throws -> URL {
        let testsDir = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        return testsDir.appendingPathComponent("Fixtures/\(name)")
    }
}
