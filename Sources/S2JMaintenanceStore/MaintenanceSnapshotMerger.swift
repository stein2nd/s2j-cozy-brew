import Foundation

public enum MaintenanceStoreError: Error, Sendable, Equatable {
    case unauthorizedSliceWriter(slice: BrewMaintenanceSliceKey, bundleID: String)
    case decodeFailed
}

@_spi(S2JFriend) public final class MaintenanceSnapshotMerger: @unchecked Sendable {
    private let lock = NSLock()
    private let fileManager: FileManager
    private let snapshotURL: URL
    private let cozyBrewBundleID = "com.s2j.CozyBrew"
    private let cliManagerBundleID = "com.s2j.CLIManager"

    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    public init(fileManager: FileManager = .default, snapshotURL: URL? = nil) {
        self.fileManager = fileManager
        self.snapshotURL = snapshotURL ?? MaintenanceStorePaths.maintenanceSnapshotURL(fileManager: fileManager)
    }

    /// Merge one brew axis. Other axes on the brew slice are preserved from disk.
    public func mergeBrewAxis(
        _ axis: BrewMaintenanceAxis,
        callerBundleID: String,
        transform: (inout BrewMaintenanceSlice, BrewMaintenanceSlice?) -> Void
    ) throws {
        guard callerBundleID == cozyBrewBundleID else {
            throw MaintenanceStoreError.unauthorizedSliceWriter(slice: .brew, bundleID: callerBundleID)
        }
        lock.lock()
        defer { lock.unlock() }

        try ensureSnapshotParentDirectory()

        let previousSnapshot = try loadSnapshot()
        let previousBrew = previousSnapshot?.slices.brew

        var brew = previousBrew ?? BrewMaintenanceSlice(
            producer: "com.s2j.cozyBrew",
            generatedAt: Date()
        )
        let priorGenerated = brew.generatedAt
        transform(&brew, previousBrew)
        brew.previousGeneratedAt = priorGenerated
        brew.generatedAt = Date()
        _ = axis

        var slices = previousSnapshot?.slices ?? MaintenanceSnapshotSlices()
        slices.brew = brew
        let snapshot = MaintenanceSnapshot(schemaVersion: 1, slices: slices)

        let data = try encoder.encode(snapshot)
        let tempURL = snapshotURL.appendingPathExtension("tmp")
        try data.write(to: tempURL, options: .atomic)
        if fileManager.fileExists(atPath: snapshotURL.path) {
            _ = try fileManager.replaceItemAt(snapshotURL, withItemAt: tempURL)
        } else {
            try fileManager.moveItem(at: tempURL, to: snapshotURL)
        }
    }

    public func mergeComposerOrNpmSlice(
        slice: BrewMaintenanceSliceKey,
        callerBundleID: String,
        transform: (inout BrewMaintenanceSlice, BrewMaintenanceSlice?) -> Void
    ) throws {
        guard callerBundleID == cliManagerBundleID, slice == .npm || slice == .composer else {
            throw MaintenanceStoreError.unauthorizedSliceWriter(slice: slice, bundleID: callerBundleID)
        }
        lock.lock()
        defer { lock.unlock() }

        try ensureSnapshotParentDirectory()

        let previousSnapshot = try loadSnapshot()
        var slices = previousSnapshot?.slices ?? MaintenanceSnapshotSlices()
        var sliceValue = (slice == .npm ? slices.npm : slices.composer)
            ?? BrewMaintenanceSlice(producer: "com.s2j.cliManager", generatedAt: Date())
        let previous = slice == .npm ? slices.npm : slices.composer
        let priorGenerated = sliceValue.generatedAt
        transform(&sliceValue, previous)
        sliceValue.previousGeneratedAt = priorGenerated
        sliceValue.generatedAt = Date()
        if slice == .npm {
            slices.npm = sliceValue
        } else {
            slices.composer = sliceValue
        }
        let snapshot = MaintenanceSnapshot(schemaVersion: 1, slices: slices)
        let data = try encoder.encode(snapshot)
        let tempURL = snapshotURL.appendingPathExtension("tmp")
        try data.write(to: tempURL, options: .atomic)
        if fileManager.fileExists(atPath: snapshotURL.path) {
            _ = try fileManager.replaceItemAt(snapshotURL, withItemAt: tempURL)
        } else {
            try fileManager.moveItem(at: tempURL, to: snapshotURL)
        }
    }

    private func loadSnapshot() throws -> MaintenanceSnapshot? {
        guard fileManager.fileExists(atPath: snapshotURL.path) else { return nil }
        let data = try Data(contentsOf: snapshotURL)
        return try? decoder.decode(MaintenanceSnapshot.self, from: data)
    }

    private func ensureSnapshotParentDirectory() throws {
        let directory = snapshotURL.deletingLastPathComponent()
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
    }
}
