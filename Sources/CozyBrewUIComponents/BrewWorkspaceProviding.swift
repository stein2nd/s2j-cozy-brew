import CozyBrewService
import SwiftUI

/// サイドバー選択時の遅延 refresh（Catalog 等）。
@MainActor
enum BrewWorkspaceShellSelectionEffects {
    static func apply(section: SidebarItem, context: BrewWorkspaceContext) async {
        let manager = context.manager
        switch section {
        case .warnings:
            await manager.refreshDoctorWarnings()
        case .security:
            await manager.refreshSecuritySnapshot()
        case .formulae:
            await manager.refreshCatalogFormulae()
        case .casks:
            await manager.refreshCatalogCasks()
        default:
            break
        }
    }
}

/// Homebrew ワークスペースの Pane ルーティング（CLI Manager の `GlobalEcosystemWorkspaceProvider` と同型）。
@MainActor
struct BrewWorkspaceProvider {
    func onSelect(section: SidebarItem, context: BrewWorkspaceContext) async {
        await BrewWorkspaceShellSelectionEffects.apply(section: section, context: context)
    }

    @ViewBuilder
    func pane(
        for section: SidebarItem?,
        context: BrewWorkspaceContext,
        searchText: String,
        onPackageSelect: @escaping (Package) -> Void
    ) -> some View {
        let manager = context.manager
        switch section {
        case .warnings:
            DoctorWarningsView(manager: manager)
        case .environment:
            BrewEnvironmentDetailView(
                manager: manager,
                appBundlePath: Bundle.main.bundlePath,
                refreshGeneration: context.environmentRefreshGeneration
            )
        case .security:
            BrewSecurityView(manager: manager)
        case .taps:
            TapListView(manager: manager, searchText: searchText)
        case .history:
            OperationHistoryView(manager: manager, searchText: searchText)
        case .installed, .outdated, .formulae, .casks, .none:
            PackageListView(
                manager: manager,
                selectedSidebarItem: section,
                searchText: searchText,
                onPackageSelect: onPackageSelect
            )
        }
    }
}
