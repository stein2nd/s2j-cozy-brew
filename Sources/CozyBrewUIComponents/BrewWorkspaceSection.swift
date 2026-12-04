import Foundation

/// ワークスペース詳細ペインの種別（S2J Source List サイドバー項目と対応）。
/// CLI Manager の `CLIManagerWorkspaceSection` と同型の役割。
public enum SidebarItem: String, CaseIterable, Identifiable, Sendable {
    case warnings = "Warnings"
    case environment = "Environment"
    case security = "Security"
    case installed = "Installed"
    case outdated = "Outdated"
    case history = "History"
    case taps = "Taps"
    case formulae = "Formulae"
    case casks = "Casks"

    public var id: String {
        rawValue
    }

    var icon: String {
        switch self {
        case .warnings: "exclamationmark.triangle.fill"
        case .environment: "gearshape.2.fill"
        case .security: "shield.lefthalf.filled"
        case .installed: "checkmark.circle.fill"
        case .outdated: "arrow.down.circle.fill"
        case .history: "clock.arrow.circlepath"
        case .taps: "square.stack.3d.up.fill"
        case .formulae: "cube.box.fill"
        case .casks: "app.badge.fill"
        }
    }

    public var localizedTitle: String {
        switch self {
        case .warnings: CozyBrewL10n.sidebarWarnings
        case .environment: CozyBrewL10n.sidebarEnvironment
        case .security: CozyBrewL10n.sidebarSecurity
        case .installed: CozyBrewL10n.sidebarInstalled
        case .outdated: CozyBrewL10n.sidebarOutdated
        case .history: CozyBrewL10n.sidebarHistory
        case .taps: CozyBrewL10n.sidebarTaps
        case .formulae: CozyBrewL10n.sidebarFormulae
        case .casks: CozyBrewL10n.sidebarCasks
        }
    }
}
