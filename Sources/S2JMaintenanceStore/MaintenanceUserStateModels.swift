import Foundation

public struct MaintenanceUserState: Codable, Sendable, Equatable {
    public var schemaVersion: Int
    public var acknowledgments: MaintenanceAcknowledgments

    public init(schemaVersion: Int = 1, acknowledgments: MaintenanceAcknowledgments = .init()) {
        self.schemaVersion = schemaVersion
        self.acknowledgments = acknowledgments
    }
}

public struct MaintenanceAcknowledgments: Codable, Sendable, Equatable {
    public var brew: MaintenanceBrewAcknowledgments?
    public var npm: MaintenanceAxisAcknowledgment?
    public var composer: MaintenanceAxisAcknowledgment?

    public init(
        brew: MaintenanceBrewAcknowledgments? = nil,
        npm: MaintenanceAxisAcknowledgment? = nil,
        composer: MaintenanceAxisAcknowledgment? = nil
    ) {
        self.brew = brew
        self.npm = npm
        self.composer = composer
    }
}

public struct MaintenanceBrewAcknowledgments: Codable, Sendable, Equatable {
    public var outdated: MaintenanceAxisAcknowledgment?
    public var doctor: MaintenanceAxisAcknowledgment?
    public var vulns: MaintenanceAxisAcknowledgment?

    public init(
        outdated: MaintenanceAxisAcknowledgment? = nil,
        doctor: MaintenanceAxisAcknowledgment? = nil,
        vulns: MaintenanceAxisAcknowledgment? = nil
    ) {
        self.outdated = outdated
        self.doctor = doctor
        self.vulns = vulns
    }
}

public struct MaintenanceAxisAcknowledgment: Codable, Sendable, Equatable {
    public var acknowledgedAt: Date?
    public var fingerprint: String?

    public init(acknowledgedAt: Date? = nil, fingerprint: String? = nil) {
        self.acknowledgedAt = acknowledgedAt
        self.fingerprint = fingerprint
    }
}
