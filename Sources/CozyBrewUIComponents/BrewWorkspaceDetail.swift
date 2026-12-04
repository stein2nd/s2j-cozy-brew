import CozyBrewService
import SwiftUI

/// メイン・ワークスペース詳細ペイン（CLI Manager の `workspaceDetail` と同型）。
struct BrewWorkspaceDetail: View {
    @ObservedObject var manager: BrewManager
    @ObservedObject var adapter: S2JSourceListAdapter
    @Binding var environmentRefreshGeneration: Int
    private let provider = BrewWorkspaceProvider()

    @State private var searchText = ""
    @State private var selectedPackage: Package?

    private var selectedSidebarItem: SidebarItem? {
        adapter.selectedSidebarItem
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if showsSearchBar {
                    WorkspacePackageSearchBar(text: $searchText)
                    Divider()
                }

                paneBody
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .clipped()
                    .environment(\.workspaceSearchText, $searchText)
            }
            .navigationTitle(detailNavigationTitle)
            .toolbar {
                if selectedPackage != nil {
                    ToolbarItem(placement: .navigation) {
                        Button {
                            selectedPackage = nil
                        } label: {
                            Label(CozyBrewL10n.back, systemImage: "chevron.backward")
                        }
                        .accessibilityLabel(CozyBrewL10n.a11yBack)
                        .keyboardShortcut(.escape, modifiers: [])
                    }
                }
            }
        }
        .onChange(of: selectedSidebarItem) { _, newSection in
            selectedPackage = nil
            clearSearchWhenNeeded(for: newSection)
            if let section = newSection {
                Task {
                    await provider.onSelect(
                        section: section,
                        context: workspaceContext
                    )
                }
            }
        }
    }

    @ViewBuilder
    private var paneBody: some View {
        if let package = selectedPackage {
            PackageDetailView(
                package: Binding(
                    get: { package },
                    set: { selectedPackage = $0 }
                ),
                manager: manager
            )
        } else {
            provider.pane(
                for: selectedSidebarItem,
                context: workspaceContext,
                searchText: searchText,
                onPackageSelect: { selectedPackage = $0 }
            )
        }
    }

    private var workspaceContext: BrewWorkspaceContext {
        BrewWorkspaceContext(
            manager: manager,
            environmentRefreshGeneration: environmentRefreshGeneration
        )
    }

    private var showsSearchBar: Bool {
        guard selectedPackage == nil else { return false }
        switch selectedSidebarItem {
        case .warnings, .environment, .security, .none:
            return false
        default:
            return true
        }
    }

    private func clearSearchWhenNeeded(for section: SidebarItem?) {
        switch section {
        case .warnings, .environment, .security, .none:
            searchText = ""
        default:
            break
        }
    }

    private var detailNavigationTitle: String {
        if let selectedPackage {
            return selectedPackage.name
        }
        return selectedSidebarItem?.localizedTitle ?? CozyBrewL10n.navigationTitle
    }
}
