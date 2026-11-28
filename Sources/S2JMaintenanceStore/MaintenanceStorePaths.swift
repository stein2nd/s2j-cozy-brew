import Foundation

public enum MaintenanceStorePaths {
    public static let appGroupIdentifier = "group.com.s2j.maintenance"
    public static let maintenanceSubdirectory = "S2JMaintenance"
    public static let snapshotFileName = "maintenance-snapshot.json"
    public static let userStateFileName = "user-state.json"

    public static func storeRoot(fileManager: FileManager = .default) -> URL {
        if let override = ProcessInfo.processInfo.environment["S2J_MAINTENANCE_STORE_ROOT"],
           !override.isEmpty
        {
            return URL(fileURLWithPath: override, isDirectory: true)
                .appendingPathComponent(maintenanceSubdirectory, isDirectory: true)
        }
        if let appGroupRoot = writableAppGroupStoreRoot(fileManager: fileManager) {
            return appGroupRoot
        }
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return appSupport
            .appendingPathComponent("com.s2j.CozyBrew", isDirectory: true)
            .appendingPathComponent(maintenanceSubdirectory, isDirectory: true)
    }

    public static func maintenanceSnapshotURL(fileManager: FileManager = .default) -> URL {
        storeRoot(fileManager: fileManager).appendingPathComponent(snapshotFileName)
    }

    public static func userStateURL(fileManager: FileManager = .default) -> URL {
        storeRoot(fileManager: fileManager).appendingPathComponent(userStateFileName)
    }

    public static func ensureStoreDirectory(fileManager: FileManager = .default) throws -> URL {
        let root = storeRoot(fileManager: fileManager)
        try fileManager.createDirectory(at: root, withIntermediateDirectories: true)
        return root
    }

    private static func writableAppGroupStoreRoot(fileManager: FileManager) -> URL? {
        guard
            let container = fileManager.containerURL(
                forSecurityApplicationGroupIdentifier: appGroupIdentifier
            ),
            fileManager.isWritableFile(atPath: container.path)
        else {
            return nil
        }
        return container.appendingPathComponent(maintenanceSubdirectory, isDirectory: true)
    }
}

/// Public read API for `maintenance-snapshot.json`.
public enum MaintenanceSnapshotReader {
    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    public static func load(fileManager: FileManager = .default) throws -> MaintenanceSnapshot? {
        let url = MaintenanceStorePaths.maintenanceSnapshotURL(fileManager: fileManager)
        guard fileManager.fileExists(atPath: url.path) else { return nil }
        let data = try Data(contentsOf: url)
        return try decoder.decode(MaintenanceSnapshot.self, from: data)
    }
}
