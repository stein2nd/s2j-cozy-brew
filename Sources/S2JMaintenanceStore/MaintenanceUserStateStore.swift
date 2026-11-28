import Foundation

public final class MaintenanceUserStateStore: @unchecked Sendable {
    private let lock = NSLock()
    private let fileManager: FileManager
    private let stateURL: URL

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

    public init(fileManager: FileManager = .default, stateURL: URL? = nil) {
        self.fileManager = fileManager
        self.stateURL = stateURL ?? MaintenanceStorePaths.userStateURL(fileManager: fileManager)
    }

    public func load() throws -> MaintenanceUserState? {
        lock.lock()
        defer { lock.unlock() }
        guard fileManager.fileExists(atPath: stateURL.path) else { return nil }
        let data = try Data(contentsOf: stateURL)
        return try decoder.decode(MaintenanceUserState.self, from: data)
    }

    public func save(_ state: MaintenanceUserState) throws {
        lock.lock()
        defer { lock.unlock() }
        _ = try MaintenanceStorePaths.ensureStoreDirectory(fileManager: fileManager)
        let data = try encoder.encode(state)
        try data.write(to: stateURL, options: .atomic)
    }
}
