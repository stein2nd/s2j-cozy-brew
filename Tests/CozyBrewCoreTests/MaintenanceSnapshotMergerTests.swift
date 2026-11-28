import Foundation
@_spi(S2JFriend) import S2JMaintenanceStore
import XCTest

final class MaintenanceSnapshotMergerTests: XCTestCase {
    func testMergeOutdatedThenDoctorPreservesAxes() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("cozybrew-maint-test-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let snapshotURL = root.appendingPathComponent("maintenance-snapshot.json")
        let merger = MaintenanceSnapshotMerger(
            fileManager: .default,
            snapshotURL: snapshotURL
        )

        try merger.mergeBrewAxis(.outdated, callerBundleID: "com.s2j.CozyBrew") { slice, _ in
            slice.counts.outdatedFormulae = 2
            slice.counts.outdatedCasks = 1
            slice.fingerprints.outdated = "sha256:abc"
        }

        try merger.mergeBrewAxis(.doctor, callerBundleID: "com.s2j.CozyBrew") { slice, _ in
            slice.counts.doctorWarnings = 3
            slice.fingerprints.doctor = "sha256:def"
        }

        let data = try Data(contentsOf: snapshotURL)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let loaded = try decoder.decode(MaintenanceSnapshot.self, from: data)
        XCTAssertEqual(loaded.slices.brew?.counts.outdatedFormulae, 2)
        XCTAssertEqual(loaded.slices.brew?.counts.doctorWarnings, 3)
        XCTAssertEqual(loaded.slices.brew?.fingerprints.outdated, "sha256:abc")
    }

    func testUnauthorizedBundleRejected() {
        let merger = MaintenanceSnapshotMerger()
        XCTAssertThrowsError(
            try merger.mergeBrewAxis(.outdated, callerBundleID: "com.example.app") { _, _ in }
        )
    }
}
