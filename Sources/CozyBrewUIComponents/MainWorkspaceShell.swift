import AppKit
import CozyBrewService
import SwiftUI

/// ワークスペース・シェル（CLI Manager の `MainWorkspaceShell` と同型）。
/// 正本: [workspace_shell_spec.md](../../docs/workspace_shell_spec.md)
public struct MainWorkspaceShell: View {
    @ObservedObject var manager: BrewManager
    @StateObject private var sourceListAdapter = S2JSourceListAdapter()
    @State private var environmentRefreshGeneration = 0
    @State private var showsUpgradeAllConfirmation = false
    @State private var isUpgradingAll = false
    @State private var upgradeAllErrorMessage: String?

    public init(manager: BrewManager) {
        self.manager = manager
    }

    public var body: some View {
        NavigationSplitView {
            CozyBrewSourceListSidebar(adapter: sourceListAdapter, manager: manager)
                .navigationSplitViewColumnWidth(min: 200, ideal: 250)
        } detail: {
            BrewWorkspaceDetail(
                manager: manager,
                adapter: sourceListAdapter,
                environmentRefreshGeneration: $environmentRefreshGeneration
            )
        }
        .toolbar {
            if sourceListAdapter.selectedSidebarItem == .outdated,
               !manager.outdatedPackages.isEmpty
            {
                ToolbarItem(placement: .automatic) {
                    Button {
                        showsUpgradeAllConfirmation = true
                    } label: {
                        Label(CozyBrewL10n.upgradeAll, systemImage: "arrow.down.circle.fill")
                    }
                    .disabled(!manager.isBrewAvailable)
                    .help(CozyBrewL10n.upgradeAllHelp)
                    .accessibilityLabel(CozyBrewL10n.a11yUpgradeAll)
                }
            }

            ToolbarItem(placement: .primaryAction) {
                workspaceRefreshButton
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .cozyBrewNavigateToWarnings)) { _ in
            sourceListAdapter.selectSidebarItem(.warnings)
            Task { await manager.refreshDoctorWarnings() }
            bringMainWindowToFront()
        }
        .onReceive(NotificationCenter.default.publisher(for: .cozyBrewNavigateToEnvironment)) { _ in
            sourceListAdapter.selectSidebarItem(.environment)
            environmentRefreshGeneration += 1
            bringMainWindowToFront()
        }
        .onReceive(NotificationCenter.default.publisher(for: .cozyBrewNavigateToSecurity)) { _ in
            sourceListAdapter.selectSidebarItem(.security)
            Task { await manager.refreshSecuritySnapshot() }
            bringMainWindowToFront()
        }
        .onOpenURL { url in
            guard url.scheme?.lowercased() == "s2j-cozy-brew" else { return }
            if url.host == "open", url.path == "/security" || url.path == "security" {
                NotificationCenter.default.post(name: .cozyBrewNavigateToSecurity, object: nil)
            }
        }
        .confirmationDialog(
            CozyBrewL10n.upgradeAllDialogTitle,
            isPresented: $showsUpgradeAllConfirmation,
            titleVisibility: .visible
        ) {
            Button(CozyBrewL10n.upgradeAllDialogConfirm) {
                Task { await performUpgradeAll() }
            }
            Button(CozyBrewL10n.actionCancel, role: .cancel) {}
        } message: {
            Text(CozyBrewL10n.upgradeAllDialogMessage(manager.outdatedPackages.count))
        }
        .overlay {
            if isUpgradingAll {
                BrewOperationOverlay(
                    title: CozyBrewL10n.upgradingAllOverlay,
                    footnote: nil,
                    style: .blocking
                )
            }
        }
        .disabled(isUpgradingAll)
        .alert(
            CozyBrewL10n.upgradeAllFailedTitle,
            isPresented: Binding(
                get: { upgradeAllErrorMessage != nil },
                set: { presented in
                    if !presented {
                        upgradeAllErrorMessage = nil
                    }
                }
            ),
            actions: {
                Button(CozyBrewL10n.actionOK, role: .cancel) {}
            },
            message: {
                Text(upgradeAllErrorMessage ?? "")
            }
        )
        .task {
            if manager.isBrewAvailable {
                await manager.refreshManagedServices()
                await manager.refreshInstalledPackages()
                await manager.refreshOutdatedPackages()
                await manager.refreshTaps()
                await manager.refreshDoctorWarnings()
            }
        }
    }

    @ViewBuilder
    private var workspaceRefreshButton: some View {
        switch sourceListAdapter.selectedSidebarItem {
        case .warnings:
            Button {
                Task { await manager.refreshDoctorWarnings() }
            } label: {
                Label(CozyBrewL10n.refresh, systemImage: "arrow.clockwise")
            }
            .disabled(manager.doctorIsLoading || !manager.isBrewAvailable)
            .accessibilityLabel(CozyBrewL10n.a11yRefresh)
        case .environment:
            Button {
                environmentRefreshGeneration += 1
            } label: {
                Label(CozyBrewL10n.refresh, systemImage: "arrow.clockwise")
            }
            .accessibilityLabel(CozyBrewL10n.a11yEnvironmentRefresh)
        case .formulae:
            Button {
                Task { await manager.refreshCatalogFormulae() }
            } label: {
                Label(CozyBrewL10n.refresh, systemImage: "arrow.clockwise")
            }
            .disabled(manager.catalogFormulaeIsLoading)
            .accessibilityLabel(CozyBrewL10n.a11yRefresh)
        case .casks:
            Button {
                Task { await manager.refreshCatalogCasks() }
            } label: {
                Label(CozyBrewL10n.refresh, systemImage: "arrow.clockwise")
            }
            .disabled(manager.catalogCasksIsLoading)
            .accessibilityLabel(CozyBrewL10n.a11yRefresh)
        case .security:
            Button {
                Task { await manager.refreshSecuritySnapshot() }
            } label: {
                Label(CozyBrewL10n.refresh, systemImage: "arrow.clockwise")
            }
            .disabled(manager.securityIsLoading || !manager.isBrewAvailable)
            .accessibilityLabel(CozyBrewL10n.a11yRefresh)
        default:
            Button {
                Task { await manager.refreshApplicationState() }
            } label: {
                Label(CozyBrewL10n.refresh, systemImage: "arrow.clockwise")
            }
            .disabled(manager.isLoading || !manager.isBrewAvailable)
            .help(CozyBrewL10n.refreshHelp)
            .accessibilityLabel(CozyBrewL10n.a11yRefresh)
        }
    }

    private func performUpgradeAll() async {
        isUpgradingAll = true
        upgradeAllErrorMessage = nil
        defer { isUpgradingAll = false }
        do {
            try await manager.upgradeAll()
        } catch {
            upgradeAllErrorMessage = error.localizedDescription
        }
    }

    private func bringMainWindowToFront() {
        NSApplication.shared.activate()
        let skippedTitles = Set([
            CozyBrewL10n.environmentWindowTitle,
            "About",
        ])
        if let main = NSApplication.shared.windows.first(where: { window in
            window.isVisible && !skippedTitles.contains(window.title)
        }) {
            main.makeKeyAndOrderFront(nil)
        }
    }
}
