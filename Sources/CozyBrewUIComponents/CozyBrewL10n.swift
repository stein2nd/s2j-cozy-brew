import CozyBrewService
import Foundation

/// CozyBrewUIComponents 用ローカライズ文字列 (`Localizable.strings` / `Bundle.module`)
public enum CozyBrewL10n: Sendable {
    private static let bundle: Bundle = {
        #if SWIFT_PACKAGE
            Bundle.module
        #else
            Bundle(for: BundleLocator.self)
        #endif
    }()

    /// システムの「優先言語」と framework 内 `*.lproj` の交差から解決する (アプリ本体に ja が無くても `Localizable.strings` を参照できる)。
    static func localizationLocale() -> Locale {
        let available = Set(bundle.localizations)
        for preference in Locale.preferredLanguages {
            let language = preference.split(separator: "-").first.map(String.init) ?? preference
            if available.contains(language) {
                return Locale(identifier: preference)
            }
        }
        let code = bundle.preferredLocalizations.first ?? "en"
        return Locale(identifier: code)
    }

    /// モジュール内 `Localizable.strings` からキーと引数で表示文字列を組み立てる。
    static func tr(_ key: String, _ args: CVarArg...) -> String {
        let locale = localizationLocale()
        let format = String(
            localized: String.LocalizationValue(key),
            bundle: bundle,
            locale: locale,
            comment: ""
        )
        guard !args.isEmpty else { return format }
        return String(format: format, locale: locale, arguments: args)
    }

    // MARK: - Sidebar

    /// サイドバーで使う表示文言（warnings）
    public static var sidebarWarnings: String {
        tr("sidebar.warnings")
    }

    /// サイドバーで使う表示文言（security）
    public static var sidebarSecurity: String {
        tr("sidebar.security")
    }

    /// 診断ウィンドウのサイドバー（Environment 行）
    public static var sidebarEnvironment: String {
        tr("sidebar.environment")
    }

    /// VoiceOver 等で読み上げる文言（sidebar・security・vulnerable）
    public static func a11ySidebarSecurityVulnerable(_ count: Int) -> String {
        tr("a11y.sidebar.security.vulnerable", count)
    }

    /// VoiceOver 等で読み上げる文言（sidebar・security・no known）
    public static var a11ySidebarSecurityNoKnown: String {
        tr("a11y.sidebar.security.no_known")
    }

    /// VoiceOver 等で読み上げる文言（sidebar・security・not confirmed）
    public static var a11ySidebarSecurityUnconfirmed: String {
        tr("a11y.sidebar.security.not_confirmed")
    }

    /// サイドバーで使う表示文言（installed）
    public static var sidebarInstalled: String {
        tr("sidebar.installed")
    }

    /// サイドバーで使う表示文言（outdated）
    public static var sidebarOutdated: String {
        tr("sidebar.outdated")
    }

    /// サイドバーで使う表示文言（history）
    public static var sidebarHistory: String {
        tr("sidebar.history")
    }

    /// サイドバーで使う表示文言（taps）
    public static var sidebarTaps: String {
        tr("sidebar.taps")
    }

    /// サイドバーで使う表示文言（formulae）
    public static var sidebarFormulae: String {
        tr("sidebar.formulae")
    }

    /// サイドバーで使う表示文言（casks）
    public static var sidebarCasks: String {
        tr("sidebar.casks")
    }

    /// サイドバーで使う表示文言（group・installed packages）
    public static var sidebarGroupInstalledPackages: String {
        tr("sidebar.group.installed_packages")
    }

    /// サイドバーで使う表示文言（group・catalog）
    public static var sidebarGroupCatalog: String {
        tr("sidebar.group.catalog")
    }

    /// アプリ全体で使う表示文言（navigation title）
    public static var navigationTitle: String {
        tr("app.navigation_title")
    }

    /// アプリメニュー「About …」
    public static var menuAbout: String {
        tr("app.menu.about")
    }

    /// About 本文（短い説明）
    public static var aboutMarkdown: String {
        tr("about.markdown")
    }

    /// About 本文（謝辞ボタン／生成ファイルの案内）
    public static var aboutAcknowledgementsGuidance: String {
        tr("about.acknowledgementsGuidance")
    }

    // MARK: - Toolbar & search

    /// ツールバーで使う表示文言（refresh）
    public static var refresh: String {
        tr("toolbar.refresh")
    }

    /// ツールバーで使う表示文言（refresh・help）
    public static var refreshHelp: String {
        tr("toolbar.refresh.help")
    }

    /// ツールバーで使う表示文言（upgrade all）
    public static var upgradeAll: String {
        tr("toolbar.upgrade_all")
    }

    /// ツールバーで使う表示文言（upgrade all・help）
    public static var upgradeAllHelp: String {
        tr("toolbar.upgrade_all.help")
    }

    /// ツールバーで使う表示文言（back）
    public static var back: String {
        tr("toolbar.back")
    }

    /// 検索で使う表示文言（placeholder）
    public static var searchPlaceholder: String {
        tr("search.placeholder")
    }

    // MARK: - Package actions

    /// 操作ボタンで使う表示文言（install）
    public static var actionInstall: String {
        tr("action.install")
    }

    /// 操作ボタンで使う表示文言（uninstall）
    public static var actionUninstall: String {
        tr("action.uninstall")
    }

    /// 操作ボタンで使う表示文言（upgrade）
    public static var actionUpgrade: String {
        tr("action.upgrade")
    }

    /// 操作ボタンで使う表示文言（cancel）
    public static var actionCancel: String {
        tr("action.cancel")
    }

    /// 操作ボタンで使う表示文言（ok）
    public static var actionOK: String {
        tr("action.ok")
    }

    // MARK: - Package list / detail

    /// パッケージ一覧・行で使う表示文言（badge・update available）
    public static var badgeUpdateAvailable: String {
        tr("package.badge.update_available")
    }

    /// パッケージ一覧・行で使う表示文言（badge・deprecated）
    public static var badgeDeprecated: String {
        tr("package.badge.deprecated")
    }

    /// パッケージ一覧・行で使う表示文言（type・formula）
    public static var typeFormula: String {
        tr("package.type.formula")
    }

    /// パッケージ一覧・行で使う表示文言（type・cask）
    public static var typeCask: String {
        tr("package.type.cask")
    }

    /// パッケージ詳細で使う表示文言（loading）
    public static var loadingPackageInfo: String {
        tr("detail.loading")
    }

    /// パッケージ詳細で使う表示文言（section・description）
    public static var sectionDescription: String {
        tr("detail.section.description")
    }

    /// パッケージ詳細で使う表示文言（section・installed version）
    public static var sectionInstalledVersion: String {
        tr("detail.section.installed_version")
    }

    /// パッケージ詳細で使う表示文言（section・homepage）
    public static var sectionHomepage: String {
        tr("detail.section.homepage")
    }

    /// パッケージ詳細で使う表示文言（section・installation）
    public static var sectionInstallation: String {
        tr("detail.section.installation")
    }

    /// パッケージ詳細で使う表示文言（section・from）
    public static var sectionFrom: String {
        tr("detail.section.from")
    }

    /// パッケージ詳細で使う表示文言（section・license）
    public static var sectionLicense: String {
        tr("detail.section.license")
    }

    /// パッケージ詳細で使う表示文言（section・dependencies）
    public static var sectionDependencies: String {
        tr("detail.section.dependencies")
    }

    /// パッケージ詳細で使う表示文言（section・build dependencies）
    public static var sectionBuildDependencies: String {
        tr("detail.section.build_dependencies")
    }

    /// パッケージ詳細で使う表示文言（section・readme）
    public static var sectionReadme: String {
        tr("detail.section.readme")
    }

    /// パッケージ詳細で使う表示文言（section・brew version）
    public static var sectionBrewVersionLine: String {
        tr("detail.section.brew_version")
    }

    /// パッケージ詳細で使う表示文言（section・installed kegs）
    public static var sectionInstalledKegs: String {
        tr("detail.section.installed_kegs")
    }

    /// パッケージ詳細で使う表示文言（section・recursive runtime）
    public static var sectionRecursiveRuntime: String {
        tr("detail.section.recursive_runtime")
    }

    /// パッケージ詳細で使う表示文言（section・options）
    public static var sectionOptions: String {
        tr("detail.section.options")
    }

    /// パッケージ詳細で使う表示文言（section・analytics）
    public static var sectionAnalytics: String {
        tr("detail.section.analytics")
    }

    /// パッケージ詳細で使う表示文言（runtime・direct）
    public static var runtimeDependencyDirect: String {
        tr("detail.runtime.direct")
    }

    /// パッケージ詳細で使う表示文言（section・status）
    public static var sectionStatus: String {
        tr("detail.section.status")
    }

    /// パッケージ詳細で使う表示文言（status・not installed）
    public static var statusNotInstalled: String {
        tr("detail.status.not_installed")
    }

    /// パッケージ詳細で使う表示文言（status・installed update）
    public static var statusInstalledUpdate: String {
        tr("detail.status.installed_update")
    }

    /// パッケージ詳細で使う表示文言（status・installed）
    public static var statusInstalled: String {
        tr("detail.status.installed")
    }

    // MARK: - Install flow

    /// インストールフローで使う表示文言（confirm・title）
    public static func installConfirmTitle(_ name: String) -> String {
        tr("install.confirm.title", name)
    }

    /// インストールフローで使う表示文言（type label）
    public static var installTypeLabel: String {
        tr("install.type_label")
    }

    /// インストールフローで使う表示文言（version label）
    public static var installVersionLabel: String {
        tr("install.version_label")
    }

    /// インストールフローで使う表示文言（failed・title）
    public static var installFailedTitle: String {
        tr("install.failed.title")
    }

    /// インストールフローで使う表示文言（progress・title）
    public static func installProgressTitle(_ name: String) -> String {
        tr("install.progress.title", name)
    }

    // MARK: - Upgrade all / doctor

    /// 一括アップグレードで使う表示文言（dialog・title）
    public static var upgradeAllDialogTitle: String {
        tr("upgrade_all.dialog.title")
    }

    /// 一括アップグレードで使う表示文言（dialog・confirm）
    public static var upgradeAllDialogConfirm: String {
        tr("upgrade_all.dialog.confirm")
    }

    /// 一括アップグレードで使う表示文言（dialog・message）
    public static func upgradeAllDialogMessage(_ count: Int) -> String {
        tr("upgrade_all.dialog.message", count)
    }

    /// 一括アップグレードで使う表示文言（failed・title）
    public static var upgradeAllFailedTitle: String {
        tr("upgrade_all.failed.title")
    }

    /// 一括アップグレードで使う表示文言（overlay・title）
    public static var upgradingAllOverlay: String {
        tr("upgrade_all.overlay.title")
    }

    /// brew doctor 画面で使う表示文言（scanning）
    public static var doctorScanning: String {
        tr("doctor.scanning")
    }

    /// brew doctor 画面で使う表示文言（could not run）
    public static var doctorCouldNotRun: String {
        tr("doctor.could_not_run")
    }

    /// brew doctor 画面で使う表示文言（no warnings）
    public static var doctorNoWarnings: String {
        tr("doctor.no_warnings")
    }

    // MARK: - Security (brew vulns)

    /// セキュリティ画面で使う表示文言（vulns unavailable・title）
    public static var securityVulnsUnavailableTitle: String {
        tr("security.vulns_unavailable.title")
    }

    /// セキュリティ画面で使う表示文言（vulns unavailable・body）
    public static var securityVulnsUnavailableBody: String {
        tr("security.vulns_unavailable.body")
    }

    /// セキュリティ画面で使う表示文言（scanning）
    public static var securityScanning: String {
        tr("security.scanning")
    }

    /// セキュリティ画面で使う表示文言（scan failed）
    public static var securityScanFailed: String {
        tr("security.scan_failed")
    }

    /// セキュリティ画面で使う表示文言（no findings）
    public static var securityNoFindings: String {
        tr("security.no_findings")
    }

    /// セキュリティ画面で使う表示文言（no findings・hint）
    public static var securityNoFindingsHint: String {
        tr("security.no_findings.hint")
    }

    /// セキュリティ画面で使う表示文言（partial scan）
    public static var securityPartialScan: String {
        tr("security.partial_scan")
    }

    /// セキュリティ画面で使う表示文言（vulnerable formulae）
    public static var securityVulnerableFormulae: String {
        tr("security.vulnerable_formulae")
    }

    /// セキュリティ画面で使う表示文言（open vulnerabilities）
    public static var securityOpenVulnerabilities: String {
        tr("security.open_vulnerabilities")
    }

    /// セキュリティ画面で使う表示文言（acknowledge）
    public static var securityAcknowledge: String {
        tr("security.acknowledge")
    }

    // MARK: - Upgrade failure / terminal

    /// アップグレード失敗で使う表示文言（failed・title）
    public static var upgradeFailed: String {
        tr("upgrade.failed.title")
    }

    /// アップグレード失敗で使う表示文言（show details）
    public static var showDetails: String {
        tr("upgrade.show_details")
    }

    /// ターミナル委譲で使う表示文言（continue）
    public static var continueInTerminal: String {
        tr("terminal.continue")
    }

    /// ターミナル委譲で使う表示文言（run）
    public static var runInTerminal: String {
        tr("terminal.run")
    }

    /// 単体アップグレードの進行オーバーレイ（Formula 等）
    public static var upgradeOverlayUpgrading: String {
        tr("upgrade.overlay.upgrading")
    }

    /// 単体アップグレードの進行オーバーレイ（Cask）
    public static var upgradeOverlayUpgradingCask: String {
        tr("upgrade.overlay.upgrading_cask")
    }

    /// 詳細画面のアンインストール進行オーバーレイ
    public static var upgradeOverlayUninstalling: String {
        tr("upgrade.overlay.uninstalling")
    }

    /// 詳細画面の汎用進行オーバーレイ
    public static var upgradeOverlayWorking: String {
        tr("upgrade.overlay.working")
    }

    /// Cask アップグレード中オーバーレイの補足
    public static var upgradeCaskPasswordHint: String {
        tr("upgrade.cask.password_hint")
    }

    /// アップグレード失敗（汎用・詳細なし）
    public static var upgradeFailureGeneric: String {
        tr("upgrade.failure.generic")
    }

    /// アップグレード失敗（管理者承認が必要な場合の導入）
    public static var upgradeFailureAdminMayRequire: String {
        tr("upgrade.failure.admin_may_require")
    }

    /// Cask が /Applications を更新する際の補足
    public static var upgradeFailureCaskApplicationsAuth: String {
        tr("upgrade.failure.cask_applications_auth")
    }

    /// App Management 確認の補足
    public static var upgradeFailureCaskAppManagement: String {
        tr("upgrade.failure.cask_app_management")
    }

    /// パスワードダイアログ承認の案内
    public static var upgradeFailurePasswordRetry: String {
        tr("upgrade.failure.password_retry")
    }

    /// ターミナル委譲 UI（Copy / Run）の案内
    public static var upgradeFailureTerminalHintCopyRun: String {
        tr("upgrade.failure.terminal_hint_copy_run")
    }

    /// 手動 `brew upgrade --cask` の案内
    public static var upgradeFailureTerminalHintBrewCask: String {
        tr("upgrade.failure.terminal_hint_brew_cask")
    }

    /// macOS が Cask 更新をブロックした場合の導入
    public static var upgradeCaskBlockedIntro: String {
        tr("upgrade.cask.blocked.intro")
    }

    /// システム設定「アプリの管理」への誘導
    public static var upgradeCaskAppManagementGuidance: String {
        tr("upgrade.cask.app_management_guidance")
    }

    /// ターミナルでの代替手順
    public static var upgradeCaskBlockedTerminalAlternative: String {
        tr("upgrade.cask.blocked.terminal_alternative")
    }

    /// ターミナル内での管理者パスワード案内
    public static var terminalPasswordAdvice: String {
        tr("terminal.password_advice")
    }

    /// ターミナル委譲のコピーボタン
    public static var terminalCopyCommand: String {
        tr("terminal.copy_command")
    }

    /// ターミナル委譲のコピー完了表示
    public static var terminalCopied: String {
        tr("terminal.copied")
    }

    /// App Management 設定へのリンク表示
    public static var upgradeAppManagementLink: String {
        tr("upgrade.app_management_link")
    }

    // MARK: - Taps

    /// Tap 操作で使う表示文言（add）
    public static var tapAdd: String {
        tr("tap.add")
    }

    /// Tap 操作で使う表示文言（add・title）
    public static var tapAddTitle: String {
        tr("tap.add.title")
    }

    /// Tap 操作で使う表示文言（add・placeholder）
    public static var tapAddPlaceholder: String {
        tr("tap.add.placeholder")
    }

    /// Tap 操作で使う表示文言（add・confirm）
    public static var tapAddConfirm: String {
        tr("tap.add.confirm")
    }

    /// Tap 操作で使う表示文言（untap）
    public static var tapUntap: String {
        tr("tap.untap")
    }

    /// Tap 操作で使う表示文言（untap・title）
    public static var tapUntapTitle: String {
        tr("tap.untap.title")
    }

    /// Tap 操作で使う表示文言（untap・message）
    public static func tapUntapMessage(_ name: String) -> String {
        tr("tap.untap.message", name)
    }

    /// ローカライズ済みの表示文言（tapUntapSummary）
    public static func tapUntapSummary(_ summary: TapRemovalSummary) -> String {
        let installedList = summary.installedNames.joined(separator: ", ")
        if summary.installedNames.isEmpty {
            return tr(
                "tap.untap.summary.no_installed",
                summary.formulaCount,
                summary.caskCount
            )
        }
        return tr(
            "tap.untap.summary",
            summary.formulaCount,
            summary.caskCount,
            summary.installedNames.count,
            installedList
        )
    }

    /// Tap 操作で使う表示文言（untap・confirm）
    public static var tapUntapConfirm: String {
        tr("tap.untap.confirm")
    }

    /// Tap 操作で使う表示文言（action failed）
    public static var tapActionFailed: String {
        tr("tap.action_failed")
    }

    /// Tap 操作で使う表示文言（working）
    public static var tapWorking: String {
        tr("tap.working")
    }

    // MARK: - Operation history

    /// 操作履歴で使う表示文言（empty）
    public static var historyEmpty: String {
        tr("history.empty")
    }

    /// 操作履歴で使う表示文言（no matches）
    public static var historyNoMatches: String {
        tr("history.no_matches")
    }

    /// 操作履歴で使う表示文言（kind・install）
    public static var historyKindInstall: String {
        tr("history.kind.install")
    }

    /// 操作履歴で使う表示文言（kind・uninstall）
    public static var historyKindUninstall: String {
        tr("history.kind.uninstall")
    }

    /// 操作履歴で使う表示文言（kind・upgrade）
    public static var historyKindUpgrade: String {
        tr("history.kind.upgrade")
    }

    /// 操作履歴で使う表示文言（kind・upgrade all）
    public static var historyKindUpgradeAll: String {
        tr("history.kind.upgrade_all")
    }

    /// 操作履歴で使う表示文言（kind・tap）
    public static var historyKindTap: String {
        tr("history.kind.tap")
    }

    /// 操作履歴で使う表示文言（kind・untap）
    public static var historyKindUntap: String {
        tr("history.kind.untap")
    }

    /// 操作履歴で使う表示文言（kind・migration）
    public static var historyKindMigration: String {
        tr("history.kind.migration")
    }

    // MARK: - Cakebrew migration

    /// Cakebrew 移行で使う表示文言（title）
    public static var cakebrewMigrationTitle: String {
        tr("cakebrew_migration.title")
    }

    /// Cakebrew 移行で使う表示文言（message version）
    public static func cakebrewMigrationMessage(_ version: String?) -> String {
        if let version, !version.isEmpty {
            return tr("cakebrew_migration.message_version", version)
        }
        return tr("cakebrew_migration.message")
    }

    /// Cakebrew 移行で使う表示文言（history count）
    public static func cakebrewMigrationHistoryCount(_ count: Int) -> String {
        tr("cakebrew_migration.history_count", count)
    }

    /// Cakebrew 移行で使う表示文言（import）
    public static var cakebrewMigrationImport: String {
        tr("cakebrew_migration.import")
    }

    /// Cakebrew 移行で使う表示文言（skip）
    public static var cakebrewMigrationSkip: String {
        tr("cakebrew_migration.skip")
    }

    // MARK: - Homebrew not installed (App からも利用)

    /// Homebrew 未検出で使う表示文言（title）
    public static var brewNotFoundTitle: String {
        tr("brew_missing.title")
    }

    /// Homebrew 未検出で使う表示文言（message）
    public static var brewNotFoundMessage: String {
        tr("brew_missing.message")
    }

    /// Homebrew 未検出で使う表示文言（instructions title）
    public static var brewInstallInstructionsTitle: String {
        tr("brew_missing.instructions_title")
    }

    /// Homebrew 未検出で使う表示文言（install auto）
    public static var brewInstallAutoButton: String {
        tr("brew_missing.install_auto")
    }

    // MARK: - Settings

    /// 設定で使う表示文言（tab・general）
    public static var settingsTabGeneral: String {
        tr("settings.tab.general")
    }

    /// 設定で使う表示文言（tab・migration）
    public static var settingsTabMigration: String {
        tr("settings.tab.migration")
    }

    /// 設定で使う表示文言（tab・privacy）
    public static var settingsTabPrivacy: String {
        tr("settings.tab.privacy")
    }

    /// 設定で使う表示文言（section・application）
    public static var settingsSectionApplication: String {
        tr("settings.section.application")
    }

    /// 設定で使う表示文言（section・environment）
    public static var settingsSectionEnvironment: String {
        tr("settings.section.environment")
    }

    /// 設定で使う表示文言（section・cakebrew）
    public static var settingsSectionCakebrew: String {
        tr("settings.section.cakebrew")
    }

    /// 設定で使う表示文言（app version）
    public static var settingsAppVersion: String {
        tr("settings.app_version")
    }

    /// 設定で使う表示文言（app build）
    public static var settingsAppBuild: String {
        tr("settings.app_build")
    }

    /// 設定で使う表示文言（cakebrew・status）
    public static var settingsCakebrewStatus: String {
        tr("settings.cakebrew.status")
    }

    /// 設定で使う表示文言（cakebrew・status・none）
    public static var settingsCakebrewStatusNone: String {
        tr("settings.cakebrew.status.none")
    }

    /// 設定で使う表示文言（cakebrew・status・pending）
    public static var settingsCakebrewStatusPending: String {
        tr("settings.cakebrew.status.pending")
    }

    /// 設定で使う表示文言（cakebrew・status・done）
    public static var settingsCakebrewStatusDone: String {
        tr("settings.cakebrew.status.done")
    }

    /// 設定で使う表示文言（cakebrew・import）
    public static var settingsCakebrewImport: String {
        tr("settings.cakebrew.import")
    }

    /// 設定で使う表示文言（cakebrew・import success）
    public static var settingsCakebrewImportSuccess: String {
        tr("settings.cakebrew.import_success")
    }

    /// 設定で使う表示文言（telemetry・toggle）
    public static var settingsTelemetryToggle: String {
        tr("settings.telemetry.toggle")
    }

    /// 設定で使う表示文言（telemetry・footer）
    public static var settingsTelemetryFooter: String {
        tr("settings.telemetry.footer")
    }

    /// VoiceOver 等で読み上げる文言（settings・open environment）
    public static var a11ySettingsOpenEnvironment: String {
        tr("a11y.settings.open_environment")
    }

    /// VoiceOver 等で読み上げる文言（settings・telemetry）
    public static var a11ySettingsTelemetry: String {
        tr("a11y.settings.telemetry")
    }

    // MARK: - Homebrew Environment

    /// Homebrew 環境で使う表示文言（window title）
    public static var environmentWindowTitle: String {
        tr("environment.window_title")
    }

    /// Homebrew 環境で使う表示文言（menu）
    public static var menuHomebrewEnvironment: String {
        tr("environment.menu")
    }

    /// Homebrew 環境で使う表示文言（loading）
    public static var environmentLoading: String {
        tr("environment.loading")
    }

    /// Homebrew 環境で使う表示文言（section・detection）
    public static var environmentSectionDetection: String {
        tr("environment.section.detection")
    }

    /// Homebrew 環境で使う表示文言（section・version）
    public static var environmentSectionVersion: String {
        tr("environment.section.version")
    }

    /// Homebrew 環境で使う表示文言（section・config）
    public static var environmentSectionConfig: String {
        tr("environment.section.config")
    }

    /// Homebrew 環境で使う表示文言（section・homebrew paths）
    public static var environmentSectionHomebrewPaths: String {
        tr("environment.section.homebrew_paths")
    }

    /// Homebrew 環境で使う表示文言（section・cozybrew data）
    public static var environmentSectionCozyBrewData: String {
        tr("environment.section.cozybrew_data")
    }

    /// Homebrew 環境で使う表示文言（section・shortcuts）
    public static var environmentSectionShortcuts: String {
        tr("environment.section.shortcuts")
    }

    /// Homebrew 環境で使う表示文言（brew not detected）
    public static var environmentBrewNotDetected: String {
        tr("environment.brew_not_detected")
    }

    /// Homebrew 環境で使う表示文言（architecture）
    public static var environmentArchitecture: String {
        tr("environment.architecture")
    }

    /// Homebrew 環境で使う表示文言（path・prefix）
    public static var environmentPathPrefix: String {
        tr("environment.path.prefix")
    }

    /// Homebrew 環境で使う表示文言（path・cellar）
    public static var environmentPathCellar: String {
        tr("environment.path.cellar")
    }

    /// Homebrew 環境で使う表示文言（path・repository）
    public static var environmentPathRepository: String {
        tr("environment.path.repository")
    }

    /// Homebrew 環境で使う表示文言（copy）
    public static var environmentCopy: String {
        tr("environment.copy")
    }

    /// Homebrew 環境で使う表示文言（copy・config）
    public static var environmentCopyConfig: String {
        tr("environment.copy.config")
    }

    /// Homebrew 環境で使う表示文言（reveal in finder）
    public static var environmentRevealInFinder: String {
        tr("environment.reveal_in_finder")
    }

    /// Homebrew 環境で使う表示文言（open terminal config）
    public static var environmentOpenTerminalConfig: String {
        tr("environment.open_terminal_config")
    }

    /// Homebrew 環境で使う表示文言（show warnings）
    public static var environmentShowWarnings: String {
        tr("environment.show_warnings")
    }

    /// VoiceOver 等で読み上げる文言（environment・refresh）
    public static var a11yEnvironmentRefresh: String {
        tr("a11y.environment.refresh")
    }

    /// VoiceOver 等で読み上げる文言（environment・terminal config）
    public static var a11yEnvironmentTerminalConfig: String {
        tr("a11y.environment.terminal_config")
    }

    /// VoiceOver 等で読み上げる文言（environment・show warnings）
    public static var a11yEnvironmentShowWarnings: String {
        tr("a11y.environment.show_warnings")
    }

    /// VoiceOver 等で読み上げる文言（environment・reveal）
    public static func a11yEnvironmentReveal(_ path: String) -> String {
        tr("a11y.environment.reveal", path)
    }

    // MARK: - Accessibility

    /// VoiceOver 等で読み上げる文言（installed）
    public static func a11yPackageRow(_ name: String, type: String, installed: Bool) -> String {
        let status = installed ? tr("a11y.installed") : tr("a11y.not_installed")
        return tr("a11y.package_row", name, type, status)
    }

    /// VoiceOver 等で読み上げる文言（search field）
    public static var a11ySearchField: String {
        tr("a11y.search_field")
    }

    /// VoiceOver 等で読み上げる文言（refresh）
    public static var a11yRefresh: String {
        tr("a11y.refresh")
    }

    /// VoiceOver 等で読み上げる文言（upgrade all）
    public static var a11yUpgradeAll: String {
        tr("a11y.upgrade_all")
    }

    /// VoiceOver 等で読み上げる文言（back）
    public static var a11yBack: String {
        tr("a11y.back")
    }

    /// VoiceOver 等で読み上げる文言（installed）
    public static var a11yInstalled: String {
        tr("a11y.installed")
    }

    /// VoiceOver 等で読み上げる文言（not installed）
    public static var a11yNotInstalled: String {
        tr("a11y.not_installed")
    }
}

private final class BundleLocator: NSObject {}
