import AppKit
import CozyBrewService
import SwiftUI

struct PackageListView: View {
    @ObservedObject var manager: BrewManager
    let selectedSidebarItem: SidebarItem?
    let searchText: String
    let onPackageSelect: (Package) -> Void

    @State private var isUpgrading = false
    @State private var upgradeOverlayTitle = "Upgrading…"
    @State private var upgradeOverlayFootnote: String?
    @State private var upgradeErrorMessage: String?
    @State private var upgradeFailurePackage: Package?
    @State private var upgradeFailureStderr: String?
    @State private var catalogPageRange: CatalogPageRange = .aThroughE
    @State private var installFlowPackage: Package?

    private var isSearchActive: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var rawDisplayedPackages: [Package] {
        let base: [Package] = {
            switch selectedSidebarItem {
            case .installed:
                return manager.installedPackages
            case .outdated:
                return manager.outdatedPackages
            case .formulae:
                if isSearchActive {
                    return manager.catalogFormulaeSnapshot()
                }
                return manager.catalogFormulaePage(catalogPageRange)
            case .casks:
                if isSearchActive {
                    return manager.catalogCasksSnapshot()
                }
                return manager.catalogCasksPage(catalogPageRange)
            default:
                return []
            }
        }()
        guard isSearchActive else { return base }
        return base.filter { PackageListFilter.matches($0, query: searchText) }
    }

    private var shouldAnnotateOutdatedStatus: Bool {
        switch selectedSidebarItem {
        case .installed, .formulae, .casks:
            true
        default:
            false
        }
    }

    private var isCatalogSidebar: Bool {
        selectedSidebarItem == .formulae || selectedSidebarItem == .casks
    }

    private var isListLoading: Bool {
        if isCatalogSidebar {
            switch selectedSidebarItem {
            case .formulae:
                return manager.catalogFormulaeIsLoading && !manager.hasCatalogFormulae
            case .casks:
                return manager.catalogCasksIsLoading && !manager.hasCatalogCasks
            default:
                return false
            }
        }
        return manager.isLoading
    }

    private var listLoadErrorMessage: String? {
        guard !isSearchActive else { return nil }
        if isCatalogSidebar {
            switch selectedSidebarItem {
            case .formulae:
                return manager.catalogFormulaeErrorMessage
            case .casks:
                return manager.catalogCasksErrorMessage
            default:
                return nil
            }
        }
        return manager.errorMessage
    }

    var displayedPackages: [Package] {
        let base = rawDisplayedPackages
        if isCatalogSidebar {
            if isSearchActive {
                return manager.sortedCatalogAlphabetically(
                    manager.annotatingOutdatedStatus(base)
                )
            }
            return base
        }
        let annotated = shouldAnnotateOutdatedStatus
            ? manager.annotatingOutdatedStatus(base)
            : base
        return manager.sortedForDisplay(annotated)
    }

    /// 画面のレイアウトと子ビューを組み立てる
    var body: some View {
        VStack(spacing: 0) {
            if isCatalogSidebar, !isSearchActive {
                CatalogPageRangeBar(
                    selection: $catalogPageRange,
                    countForRange: catalogPageCount(for:)
                )
                Divider()
            }

            Group {
                if isListLoading {
                    ProgressView()
                } else if displayedPackages.isEmpty {
                    VStack(spacing: 16) {
                        let showLoadError = listLoadErrorMessage != nil
                        Image(systemName: showLoadError ? "exclamationmark.triangle" : "tray")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        Text(
                            isSearchActive
                                ? "No matching packages"
                                : (showLoadError ? "Could not load packages" : emptyCatalogMessage)
                        )
                        .font(.headline)
                        .foregroundColor(.secondary)
                        if showLoadError, let errorMessage = listLoadErrorMessage {
                            Text(errorMessage)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if isCatalogSidebar {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(displayedPackages, id: \.listRowID) { package in
                                catalogPackageRow(package)
                                Divider()
                            }
                        }
                    }
                    .id(catalogListRefreshToken)
                } else {
                    List {
                        ForEach(displayedPackages, id: \.listRowID) { package in
                            catalogPackageRow(package)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay {
            if isUpgrading {
                BrewOperationOverlay(
                    title: upgradeOverlayTitle,
                    footnote: upgradeOverlayFootnote,
                    style: upgradeOverlayFootnote == nil ? .blocking : .passwordFriendly
                )
            }
        }
        .disabled(isUpgrading)
        .onChange(of: selectedSidebarItem) { _, newItem in
            if newItem == .formulae || newItem == .casks {
                catalogPageRange = .aThroughE
            }
        }
        .task(id: selectedSidebarItem) {
            guard !isSearchActive else { return }
            switch selectedSidebarItem {
            case .formulae:
                if !manager.hasCatalogFormulae {
                    await manager.refreshCatalogFormulae()
                }
            case .casks:
                if !manager.hasCatalogCasks {
                    await manager.refreshCatalogCasks()
                }
            default:
                break
            }
        }
        .onChange(of: manager.isLoading) { wasLoading, isLoading in
            guard wasLoading, !isLoading, upgradeErrorMessage != nil else { return }
            if let failed = upgradeFailurePackage,
               !manager.outdatedPackages.contains(where: { $0.listRowID == failed.listRowID })
            {
                upgradeErrorMessage = nil
                upgradeFailurePackage = nil
                upgradeFailureStderr = nil
            }
        }
        .sheet(item: $installFlowPackage) { package in
            InstallFlowView(
                package: package,
                onConfirm: {
                    try await manager.install(package)
                    await manager.refreshInstalledPackages()
                },
                onCancel: {
                    installFlowPackage = nil
                }
            )
        }
    }

    private var catalogListRefreshToken: Int {
        switch selectedSidebarItem {
        case .formulae:
            manager.catalogFormulaeGeneration
        case .casks:
            manager.catalogCasksGeneration
        default:
            0
        }
    }

    private func catalogPageCount(for range: CatalogPageRange) -> Int {
        switch selectedSidebarItem {
        case .formulae:
            manager.catalogFormulaeCount(for: range)
        case .casks:
            manager.catalogCasksCount(for: range)
        default:
            0
        }
    }

    /// カタログ一覧の1行（行タップ・失敗パネル付き）
    private func catalogPackageRow(_ package: Package) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            PackageRowView(
                package: package,
                brewServiceStatus: manager.managedService(for: package)?.status,
                onInstall: {
                    installFlowPackage = package
                },
                onUninstall: {
                    Task {
                        try? await manager.uninstall(package)
                        await manager.refreshInstalledPackages()
                    }
                },
                onUpgrade: {
                    Task { await performUpgrade(package) }
                }
            )
            .contentShape(Rectangle())
            .onTapGesture {
                onPackageSelect(package)
            }

            if showsUpgradeFailure(for: package) {
                PackageUpgradeFailurePanel(
                    message: upgradeErrorMessage ?? "",
                    package: package,
                    stderr: upgradeFailureStderr
                )
                .padding(.horizontal, 8)
                .padding(.bottom, 8)
            }
        }
    }

    /// 指定パッケージに対するアップグレード失敗 UI を出すか
    private func showsUpgradeFailure(for package: Package) -> Bool {
        guard upgradeErrorMessage != nil,
              let failed = upgradeFailurePackage,
              failed.listRowID == package.listRowID
        else {
            return false
        }
        return true
    }

    private var emptyCatalogMessage: String {
        if isCatalogSidebar, !isSearchActive, listLoadErrorMessage == nil {
            return "No packages in \(catalogPageRange.rawValue)"
        }
        return "No packages found"
    }

    /// 一覧から単一パッケージのアップグレードを実行する
    private func performUpgrade(_ package: Package) async {
        isUpgrading = true
        upgradeErrorMessage = nil
        upgradeFailurePackage = nil
        upgradeFailureStderr = nil
        upgradeOverlayTitle = package.type == .cask
            ? CozyBrewL10n.upgradeOverlayUpgradingCask
            : CozyBrewL10n.upgradeOverlayUpgrading
        upgradeOverlayFootnote = package.type == .cask ? CozyBrewL10n.upgradeCaskPasswordHint : nil
        defer {
            isUpgrading = false
            upgradeOverlayTitle = CozyBrewL10n.upgradeOverlayUpgrading
            upgradeOverlayFootnote = nil
        }

        do {
            try await manager.upgrade(package)
            await manager.refreshInstalledPackages()
            await manager.refreshOutdatedPackages()
            await manager.refreshManagedServices()
        } catch {
            upgradeFailurePackage = package
            if case let BrewManagerError.upgradeFailed(stderr) = error {
                upgradeFailureStderr = stderr
                upgradeErrorMessage = CozyBrewL10n.upgradeFailure(from: stderr, packageType: package.type)
            } else {
                upgradeFailureStderr = ""
                upgradeErrorMessage = error.localizedDescription
            }
        }
    }
}

struct BrewSecurityView: View {
    @ObservedObject var manager: BrewManager

    /// 画面のレイアウトと子ビューを組み立てる
    var body: some View {
        Group {
            if !manager.securityVulnsCommandAvailable {
                ContentUnavailableView(
                    CozyBrewL10n.securityVulnsUnavailableTitle,
                    systemImage: "arrow.up.circle",
                    description: Text(CozyBrewL10n.securityVulnsUnavailableBody)
                )
            } else if manager.securityIsLoading, manager.securityFindings.isEmpty {
                ProgressView(CozyBrewL10n.securityScanning)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = manager.securityErrorMessage, manager.securityFindings.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "shield.slash")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text(CozyBrewL10n.securityScanFailed)
                        .font(.headline)
                    Text(error)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if manager.securityFindings.isEmpty {
                ContentUnavailableView(
                    CozyBrewL10n.securityNoFindings,
                    systemImage: "checkmark.shield",
                    description: Text(CozyBrewL10n.securityNoFindingsHint)
                )
            } else {
                List {
                    if !manager.securityScanComplete {
                        Section {
                            Text(CozyBrewL10n.securityPartialScan)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    Section {
                        LabeledContent(
                            CozyBrewL10n.securityVulnerableFormulae,
                            value: "\(manager.vulnerableFormulaCount)"
                        )
                        LabeledContent(
                            CozyBrewL10n.securityOpenVulnerabilities,
                            value: "\(manager.openVulnerabilityCount)"
                        )
                    }
                    ForEach(manager.securityFindings) { finding in
                        Section {
                            ForEach(finding.vulnerabilities ?? [], id: \.id) { vuln in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(vuln.id)
                                        .font(.headline)
                                    if let severity = vuln.severity {
                                        Text(severity)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    if let summary = vuln.summary {
                                        Text(summary)
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                        } header: {
                            Text(finding.formula)
                                .textCase(nil)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// `brew doctor` Warning 一覧
struct DoctorWarningsView: View {
    @ObservedObject var manager: BrewManager

    /// 画面のレイアウトと子ビューを組み立てる
    var body: some View {
        Group {
            if manager.doctorIsLoading, manager.doctorWarnings.isEmpty {
                ProgressView(CozyBrewL10n.doctorScanning)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = manager.doctorErrorMessage {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text(CozyBrewL10n.doctorCouldNotRun)
                        .font(.headline)
                    Text(error)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if manager.doctorWarnings.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 48))
                        .foregroundColor(.green)
                    Text(CozyBrewL10n.doctorNoWarnings)
                        .font(.headline)
                    if let preamble = manager.doctorPreamble {
                        Text(preamble)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    if let preamble = manager.doctorPreamble {
                        Section {
                            Text(preamble)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    ForEach(manager.doctorWarnings) { warning in
                        Section {
                            ForEach(warning.bodyLines, id: \.self) { line in
                                Text(line)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            ForEach(warning.items, id: \.self) { item in
                                Label(item, systemImage: "smallcircle.filled.circle")
                                    .font(.body.monospaced())
                            }
                        } header: {
                            Text(warning.title)
                                .font(.headline)
                                .foregroundColor(.orange)
                                .textCase(nil)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Tap 一覧
struct TapListView: View {
    @ObservedObject var manager: BrewManager
    let searchText: String

    @State private var showsAddTap = false
    @State private var newTapName = ""
    @State private var tapToRemove: Tap?
    @State private var untapSummary: TapRemovalSummary?
    @State private var tapActionError: String?
    @State private var isTapActionRunning = false

    private var isSearchActive: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var displayedTaps: [Tap] {
        let base = manager.taps
        guard isSearchActive else { return base }
        let needle = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return base.filter {
            $0.name.localizedCaseInsensitiveContains(needle)
                || $0.user.localizedCaseInsensitiveContains(needle)
                || $0.repo.localizedCaseInsensitiveContains(needle)
        }
    }

    /// 画面のレイアウトと子ビューを組み立てる
    var body: some View {
        Group {
            if manager.isLoading, manager.taps.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if displayedTaps.isEmpty {
                VStack(spacing: 16) {
                    let showLoadError = !isSearchActive && manager.tapsErrorMessage != nil
                    Image(systemName: showLoadError ? "exclamationmark.triangle" : "tray")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text(
                        isSearchActive
                            ? "No matching taps"
                            : (showLoadError ? "Could not load taps" : "No taps found")
                    )
                    .font(.headline)
                    .foregroundColor(.secondary)
                    if showLoadError, let message = manager.tapsErrorMessage {
                        Text(message)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(displayedTaps) { tap in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(tap.name)
                            .font(.headline)
                        if let remote = tap.remote, !remote.isEmpty {
                            Text(remote)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                    }
                    .padding(.vertical, 4)
                    .contextMenu {
                        if tap.official != true {
                            Button(CozyBrewL10n.tapUntap, role: .destructive) {
                                tapToRemove = tap
                            }
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    newTapName = ""
                    showsAddTap = true
                } label: {
                    Label(CozyBrewL10n.tapAdd, systemImage: "plus")
                }
                .disabled(!manager.isBrewAvailable || isTapActionRunning)
                .accessibilityLabel(CozyBrewL10n.tapAdd)
            }
        }
        .sheet(isPresented: $showsAddTap) {
            VStack(alignment: .leading, spacing: 16) {
                Text(CozyBrewL10n.tapAddTitle)
                    .font(.headline)
                TextField(CozyBrewL10n.tapAddPlaceholder, text: $newTapName)
                HStack {
                    Button(CozyBrewL10n.actionCancel) {
                        showsAddTap = false
                    }
                    Spacer()
                    Button(CozyBrewL10n.tapAddConfirm) {
                        Task { await submitAddTap() }
                    }
                    .keyboardShortcut(.defaultAction)
                    .disabled(newTapName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .padding(20)
            .frame(minWidth: 360)
        }
        .confirmationDialog(
            CozyBrewL10n.tapUntapTitle,
            isPresented: Binding(
                get: { tapToRemove != nil },
                set: {
                    if !$0 {
                        tapToRemove = nil
                    }
                }
            ),
            titleVisibility: .visible
        ) {
            if let tap = tapToRemove {
                Button(CozyBrewL10n.tapUntapConfirm, role: .destructive) {
                    Task { await submitUntap(tap) }
                }
            }
            Button(CozyBrewL10n.actionCancel, role: .cancel) {
                tapToRemove = nil
            }
        } message: {
            if let tap = tapToRemove {
                if let untapSummary {
                    Text(
                        "\(CozyBrewL10n.tapUntapMessage(tap.name))\n\n"
                            + CozyBrewL10n.tapUntapSummary(untapSummary)
                    )
                } else {
                    Text(CozyBrewL10n.tapUntapMessage(tap.name))
                }
            }
        }
        .alert(CozyBrewL10n.tapActionFailed, isPresented: Binding(
            get: { tapActionError != nil },
            set: {
                if !$0 {
                    tapActionError = nil
                }
            }
        )) {
            Button(CozyBrewL10n.actionOK, role: .cancel) {}
        } message: {
            Text(tapActionError ?? "")
        }
        .overlay {
            if isTapActionRunning {
                BrewOperationOverlay(title: CozyBrewL10n.tapWorking, footnote: nil, style: .blocking)
            }
        }
        .disabled(isTapActionRunning)
        .onChange(of: tapToRemove?.id) { _, tapID in
            untapSummary = nil
            guard let tapID, let tap = tapToRemove, tap.id == tapID else { return }
            Task {
                untapSummary = await manager.tapRemovalSummary(for: tap)
            }
        }
    }

    /// 入力された Tap 名で `brew tap` を実行する
    private func submitAddTap() async {
        isTapActionRunning = true
        defer { isTapActionRunning = false }
        do {
            try await manager.addTap(named: newTapName)
            showsAddTap = false
        } catch {
            tapActionError = error.localizedDescription
        }
    }

    /// 選択した Tap を `brew untap` で削除する
    private func submitUntap(_ tap: Tap) async {
        isTapActionRunning = true
        defer { isTapActionRunning = false }
        do {
            try await manager.removeTap(tap)
        } catch {
            tapActionError = error.localizedDescription
        }
    }
}
