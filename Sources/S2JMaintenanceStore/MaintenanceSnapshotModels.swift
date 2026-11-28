import Foundation

/// App Group 上の `maintenance-snapshot.json` ルート (schema v1).
public struct MaintenanceSnapshot: Codable, Sendable, Equatable {
    public var schemaVersion: Int
    public var slices: MaintenanceSnapshotSlices

    public init(schemaVersion: Int = 1, slices: MaintenanceSnapshotSlices) {
        self.schemaVersion = schemaVersion
        self.slices = slices
    }
}

public struct MaintenanceSnapshotSlices: Codable, Sendable, Equatable {
    public var brew: BrewMaintenanceSlice?
    public var npm: BrewMaintenanceSlice?
    public var composer: BrewMaintenanceSlice?

    public init(
        brew: BrewMaintenanceSlice? = nil,
        npm: BrewMaintenanceSlice? = nil,
        composer: BrewMaintenanceSlice? = nil
    ) {
        self.brew = brew
        self.npm = npm
        self.composer = composer
    }
}

public struct BrewMaintenanceSlice: Codable, Sendable, Equatable {
    public var producer: String
    public var generatedAt: Date
    public var previousGeneratedAt: Date?
    public var brewVersion: String?
    public var counts: BrewMaintenanceCounts
    public var freshness: BrewMaintenanceFreshness
    public var complete: BrewMaintenanceComplete
    public var capabilities: BrewMaintenanceCapabilities
    public var delta: BrewMaintenanceDelta
    public var fingerprints: BrewMaintenanceFingerprints

    public init(
        producer: String,
        generatedAt: Date,
        previousGeneratedAt: Date? = nil,
        brewVersion: String? = nil,
        counts: BrewMaintenanceCounts = .init(),
        freshness: BrewMaintenanceFreshness = .init(),
        complete: BrewMaintenanceComplete = .init(),
        capabilities: BrewMaintenanceCapabilities = .init(),
        delta: BrewMaintenanceDelta = .init(),
        fingerprints: BrewMaintenanceFingerprints = .init()
    ) {
        self.producer = producer
        self.generatedAt = generatedAt
        self.previousGeneratedAt = previousGeneratedAt
        self.brewVersion = brewVersion
        self.counts = counts
        self.freshness = freshness
        self.complete = complete
        self.capabilities = capabilities
        self.delta = delta
        self.fingerprints = fingerprints
    }
}

public struct BrewMaintenanceCounts: Codable, Sendable, Equatable {
    public var outdatedFormulae: Int?
    public var outdatedCasks: Int?
    public var doctorWarnings: Int?
    public var vulnerableFormulaCount: Int?
    public var openVulnerabilityCount: Int?

    public init(
        outdatedFormulae: Int? = nil,
        outdatedCasks: Int? = nil,
        doctorWarnings: Int? = nil,
        vulnerableFormulaCount: Int? = nil,
        openVulnerabilityCount: Int? = nil
    ) {
        self.outdatedFormulae = outdatedFormulae
        self.outdatedCasks = outdatedCasks
        self.doctorWarnings = doctorWarnings
        self.vulnerableFormulaCount = vulnerableFormulaCount
        self.openVulnerabilityCount = openVulnerabilityCount
    }
}

public struct BrewMaintenanceFreshness: Codable, Sendable, Equatable {
    public var outdatedAt: Date?
    public var doctorAt: Date?
    public var vulnsAt: Date?

    public init(outdatedAt: Date? = nil, doctorAt: Date? = nil, vulnsAt: Date? = nil) {
        self.outdatedAt = outdatedAt
        self.doctorAt = doctorAt
        self.vulnsAt = vulnsAt
    }
}

public struct BrewMaintenanceComplete: Codable, Sendable, Equatable {
    public var vulnsScan: Bool?

    public init(vulnsScan: Bool? = nil) {
        self.vulnsScan = vulnsScan
    }
}

public struct BrewMaintenanceCapabilities: Codable, Sendable, Equatable {
    public var vulnsCommand: Bool?

    public init(vulnsCommand: Bool? = nil) {
        self.vulnsCommand = vulnsCommand
    }
}

public struct BrewMaintenanceDelta: Codable, Sendable, Equatable {
    public var outdatedFormulaeAdded: [String]
    public var outdatedFormulaeRemoved: [String]
    public var doctorWarningsDelta: Int
    public var vulnerableFormulaeAdded: [String]
    public var vulnerableFormulaeRemoved: [String]
    public var openVulnerabilityCountDelta: Int

    public init(
        outdatedFormulaeAdded: [String] = [],
        outdatedFormulaeRemoved: [String] = [],
        doctorWarningsDelta: Int = 0,
        vulnerableFormulaeAdded: [String] = [],
        vulnerableFormulaeRemoved: [String] = [],
        openVulnerabilityCountDelta: Int = 0
    ) {
        self.outdatedFormulaeAdded = outdatedFormulaeAdded
        self.outdatedFormulaeRemoved = outdatedFormulaeRemoved
        self.doctorWarningsDelta = doctorWarningsDelta
        self.vulnerableFormulaeAdded = vulnerableFormulaeAdded
        self.vulnerableFormulaeRemoved = vulnerableFormulaeRemoved
        self.openVulnerabilityCountDelta = openVulnerabilityCountDelta
    }
}

public struct BrewMaintenanceFingerprints: Codable, Sendable, Equatable {
    public var outdated: String?
    public var doctor: String?
    public var vulns: String?

    public init(outdated: String? = nil, doctor: String? = nil, vulns: String? = nil) {
        self.outdated = outdated
        self.doctor = doctor
        self.vulns = vulns
    }
}

public enum BrewMaintenanceSliceKey: String, Sendable {
    case brew
    case npm
    case composer
}

public enum BrewMaintenanceAxis: String, Sendable {
    case outdated
    case doctor
    case vulns
}
