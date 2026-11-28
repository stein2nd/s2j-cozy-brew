@testable import CozyBrewService
import Foundation
import XCTest

final class BrewVulnsSummaryTests: XCTestCase {
    func testDecodeHomebrew7SampleFixture() throws {
        let url = try fixtureURL(name: "brew-vulns-homebrew7-sample.json")
        let data = try Data(contentsOf: url)
        let scan = try BrewVulnsParser.decode(data: data)
        XCTAssertFalse(scan.findings.isEmpty)
        XCTAssertEqual(scan.findings.count, 22)
    }

    func testPatchedVulnerabilityObjectsDecodeAsIDs() throws {
        let url = try fixtureURL(name: "brew-vulns-patched-objects.json")
        let data = try Data(contentsOf: url)
        let scan = try BrewVulnsParser.decode(data: data)
        let libssh = try XCTUnwrap(scan.findings.first { $0.formula == "libssh2" })
        XCTAssertEqual(libssh.patched, ["CVE-2025-15661"])
        let summary = BrewVulnsSummary.make(from: scan)
        XCTAssertEqual(summary.vulnerableFormulaCount, 2)
        XCTAssertEqual(summary.openVulnerabilityCount, 2)
    }

    func testGoldenCountsFromFixture() throws {
        let url = try fixtureURL(name: "brew-vulns-single-cve.json")
        let data = try Data(contentsOf: url)
        let scan = try BrewVulnsParser.decode(data: data)
        let summary = BrewVulnsSummary.make(from: scan)

        XCTAssertEqual(summary.vulnerableFormulaCount, 1)
        XCTAssertEqual(summary.openVulnerabilityCount, 1)
        XCTAssertEqual(summary.vulnerableFormulaNames, ["openssl@3"])
    }

    private func fixtureURL(name: String) throws -> URL {
        let testsDir = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        return testsDir.appendingPathComponent("Fixtures/\(name)")
    }
}
