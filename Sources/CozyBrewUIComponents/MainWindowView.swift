import CozyBrewService
import SwiftUI

/// Cakebrew 移行シート等のアプリ chrome。ワークスペース骨格は `MainWorkspaceShell`（CLI Manager 同型）。
public struct MainWindowView: View {
    @ObservedObject var manager: BrewManager
    @State private var showsCakebrewMigration = false
    @State private var cakebrewLegacy: CakebrewLegacyPreferences?

    public init(manager: BrewManager) {
        self.manager = manager
    }

    public var body: some View {
        MainWorkspaceShell(manager: manager)
            .onAppear {
                if cakebrewLegacy == nil,
                   let legacy = CakebrewMigration.detectLegacyPreferences(),
                   !CakebrewMigration.hasCompletedMigration()
                {
                    cakebrewLegacy = legacy
                    showsCakebrewMigration = true
                }
            }
            .sheet(isPresented: $showsCakebrewMigration) {
                if let legacy = cakebrewLegacy {
                    CakebrewMigrationSheet(legacy: legacy, manager: manager) {
                        showsCakebrewMigration = false
                    }
                }
            }
    }
}
