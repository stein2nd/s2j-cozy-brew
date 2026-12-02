import CozyBrewCore
import Foundation

// MARK: - Security (brew vulns) & maintenance snapshot

extension BrewManager {
    /// サイドバーバッジ (Security)
    public var vulnerableFormulaCount: Int {
        securitySummary?.vulnerableFormulaCount ?? 0
    }

    /// 未パッチ脆弱性の件数合計
    public var openVulnerabilityCount: Int {
        securitySummary?.openVulnerabilityCount ?? 0
    }

    /// 現行 `slices.brew.fingerprints.vulns` と確認済み fingerprint が一致しない
    public var securityVulnsNeedsAcknowledgment: Bool {
        guard let current = currentMaintenanceVulnsFingerprint() else { return false }
        guard let acknowledged = securityVulnsAcknowledgedFingerprint else { return true }
        return acknowledged != current
    }

    /// 前回スナップショット時点の outdated Formula 名（差分計算用）
    var snapshotOutdatedFormulaNames: [String] {
        get { UserDefaults.standard.stringArray(forKey: "BrewManager.snapshotOutdatedFormulaNames") ?? [] }
        set { UserDefaults.standard.set(newValue, forKey: "BrewManager.snapshotOutdatedFormulaNames") }
    }

    /// 前回スナップショット時点の脆弱 Formula 名（差分計算用）
    var snapshotVulnerableFormulaNames: [String] {
        get { UserDefaults.standard.stringArray(forKey: "BrewManager.snapshotVulnerableFormulaNames") ?? [] }
        set { UserDefaults.standard.set(newValue, forKey: "BrewManager.snapshotVulnerableFormulaNames") }
    }

    /// `brew vulns` を実行し UI とメンテナンススナップショットを更新する
    public func refreshSecuritySnapshot() async {
        guard isBrewAvailable else {
            securityErrorMessage = "Homebrew is not available"
            return
        }

        securityIsLoading = true
        securityErrorMessage = nil
        securityLastRefreshSucceeded = false
        defer { securityIsLoading = false }

        let vulnsAvailable = await probeVulnsCommandAvailable()
        securityVulnsCommandAvailable = vulnsAvailable
        let brewVersion = await currentBrewVersionString()

        guard vulnsAvailable else {
            securityFindings = []
            securitySummary = nil
            securityLastRefreshSucceeded = false
            do {
                try maintenanceCoordinator.setVulnsCapabilityUnavailable(brewVersion: brewVersion)
            } catch {
                securityErrorMessage = error.localizedDescription
            }
            return
        }

        do {
            let result = try await brewProcess.run(["vulns", "--json"])
            let jsonPayload = BrewVulnsParser.jsonPayload(from: result.stdout)
            guard !jsonPayload.isEmpty else {
                if let cached = loadCachedVulnsScan() {
                    applyVulnsScan(cached, brewVersion: brewVersion)
                    securityErrorMessage = result.errorMessage
                    return
                }
                securityErrorMessage = result.errorMessage.isEmpty
                    ? "brew vulns produced no JSON output"
                    : result.errorMessage
                return
            }

            let scan = try BrewVulnsParser.decode(stdout: jsonPayload)
            try cache.saveData(Data(jsonPayload.utf8), forKey: .securityVulnsJSON)
            applyVulnsScan(scan, brewVersion: brewVersion, countsAsRefreshSuccess: true)
            if !result.isSuccess, !result.stderr.isEmpty {
                securityErrorMessage = result.stderr.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        } catch {
            if let cached = loadCachedVulnsScan() {
                applyVulnsScan(cached, brewVersion: brewVersion)
                securityErrorMessage = "Using cached scan: \(error.localizedDescription)"
            } else {
                securityFindings = []
                securitySummary = nil
                securityLastRefreshSucceeded = false
                securityErrorMessage = "Failed to run brew vulns: \(error.localizedDescription)"
            }
        }
    }

    /// outdated 一覧からメンテナンススナップショットへマージする（失敗は無視）
    func mergeMaintenanceOutdatedSnapshotIfPossible(brewVersion: String?) {
        let formulae = outdatedPackages.filter { $0.type == .formula }.count
        let casks = outdatedPackages.filter { $0.type == .cask }.count
        let lines = outdatedPackages.map { "\($0.name)@\($0.version ?? "")" }
        let previousNames = snapshotOutdatedFormulaNames
        do {
            try maintenanceCoordinator.mergeOutdated(
                outdatedFormulae: formulae,
                outdatedCasks: casks,
                outdatedPackageLines: lines,
                previousOutdatedFormulaNames: previousNames,
                brewVersion: brewVersion
            )
            snapshotOutdatedFormulaNames = outdatedPackages
                .filter { $0.type == .formula }
                .map(\.name)
        } catch {
            // スナップショット失敗は GUI 一覧を壊さない
        }
    }

    /// doctor 警告からメンテナンススナップショットへマージする（失敗は無視）
    func mergeMaintenanceDoctorSnapshotIfPossible(brewVersion: String?) {
        let titles = doctorWarnings.map(\.title)
        do {
            try maintenanceCoordinator.mergeDoctor(warningTitles: titles, brewVersion: brewVersion)
        } catch {}
    }

    /// デコード済み vulns 結果を UI・スナップショット・確認状態へ反映する
    func applyVulnsScan(
        _ scan: BrewVulnsScanResult,
        brewVersion: String?,
        countsAsRefreshSuccess: Bool = false
    ) {
        let summary = BrewVulnsSummary.make(from: scan)
        securityFindings = scan.findings.filter { finding in
            summary.vulnerableFormulaNames.contains(finding.formula)
        }
        securitySummary = summary
        securityScanComplete = scan.complete ?? false
        securityCheckedFormulaCount = scan.checked

        let previousNames = snapshotVulnerableFormulaNames
        do {
            try maintenanceCoordinator.mergeVulns(
                summary: summary,
                previousVulnerableFormulaNames: previousNames,
                complete: scan.complete ?? false,
                vulnsCommand: true,
                brewVersion: brewVersion
            )
            snapshotVulnerableFormulaNames = summary.vulnerableFormulaNames
            reloadSecurityAcknowledgmentState()
        } catch {
            securityErrorMessage = error.localizedDescription
        }

        if countsAsRefreshSuccess {
            securityLastRefreshSucceeded = true
        }
    }

    /// ディスクキャッシュから最後の vulns スキャンを読み込む
    func loadCachedVulnsScan() -> BrewVulnsScanResult? {
        guard let data = cache.loadData(forKey: .securityVulnsJSON, ttl: 86400 * 30) else { return nil }
        return try? BrewVulnsParser.decode(data: data)
    }

    /// 現在の Homebrew が `brew vulns` サブコマンドを持つか試す
    func probeVulnsCommandAvailable() async -> Bool {
        do {
            let help = try await brewProcess.run(["vulns", "-h"])
            return help.isSuccess
        } catch {
            return false
        }
    }

    /// `brew --version` の先頭行を返す
    func currentBrewVersionString() async -> String? {
        do {
            let result = try await brewProcess.run(["--version"])
            let line = result.stdout.split(separator: "\n").first.map(String.init)
            return line?.trimmingCharacters(in: .whitespacesAndNewlines)
        } catch {
            return nil
        }
    }

    /// `MaintenanceUserState` を読み込む (P5)。
    public func loadMaintenanceUserState() throws -> MaintenanceUserState? {
        try MaintenanceUserStateStore().load()
    }

    /// brew vulns 軸を確認済みに更新 (`user-state.json` §3.4)。
    public func acknowledgeBrewVulns() throws {
        guard let fingerprint = currentMaintenanceVulnsFingerprint() else { return }
        var state = try MaintenanceUserStateStore().load() ?? MaintenanceUserState()
        var brew = state.acknowledgments.brew ?? MaintenanceBrewAcknowledgments()
        brew.vulns = MaintenanceAxisAcknowledgment(acknowledgedAt: Date(), fingerprint: fingerprint)
        state.acknowledgments.brew = brew
        try MaintenanceUserStateStore().save(state)
        securityVulnsAcknowledgedFingerprint = fingerprint
    }

    /// ユーザー確認済み vulns 指紋をストアからメモリへ再読込する
    func reloadSecurityAcknowledgmentState() {
        securityVulnsAcknowledgedFingerprint = try? MaintenanceUserStateStore().load()?
            .acknowledgments.brew?.vulns?.fingerprint
    }

    /// 現行メンテナンススナップショットの vulns 指紋を返す
    func currentMaintenanceVulnsFingerprint() -> String? {
        try? MaintenanceSnapshotReader.load()?.slices.brew?.fingerprints.vulns
    }
}
