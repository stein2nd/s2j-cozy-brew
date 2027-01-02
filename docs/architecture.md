# S2J CozyBrew — コード構造と責務

## 1. モジュール分割 (推奨) `{@architecture:s1}`

* **CozyBrewApp (App Target)**

  * 目的:
    * アプリケーション固有のリソース (Assets、Info.plist、App Sandbox/entitlements、メニュー定義、配布設定) を管理します。
    * **単一プロセス** (`LSMultipleInstancesProhibited` + `SingleInstanceLaunchGuard`) と **単一メイン `Window`** (About / Settings は別シーン可)。[COMMON_SPEC.md](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC.md) §2–3。
  * 依存:
    * `s2j-cozy-brew` (ライブラリ製品) と外部 S2J パッケージ群です。

* **s2j-cozy-brew (Swift Package)**

  * ライブラリ製品:
    * `CozyBrewCore` (library): BrewCore (Process ラッパー、バイナリ検出、インストーラ)、型定義
    * `CozyBrewService` (library): BrewService (JSON パース、キャッシュ、ViewModel/ObservableObject)
    * `CozyBrewUIComponents` (library): 再利用可能な SwiftUI コンポーネント (PackageRow, PackageDetail, InstallFlow)
  * 目的:
    * 他プロジェクトでも利用可能なロジックと UI 部品を提供します。

* **外部依存パッケージ**

  * `s2j-source-list` (サイドバー)
  * `s2j-about-window` (About ウィンドウ)

* **依存関係の更新**

  * npm (`@s2j/docs-linter`) と SPM (上記2パッケージ) の更新手順は [dependency_updates.md](dependency_updates.md) にまとめています。
  * SPM の推奨: `npm run swift:ncu` で確認 → `npm run swift:ncu:update` で最新化 → `swift build` で確認。
  * 現在は `Package.swift` で各リポジトリの `main` を参照し、確定 revision は `Package.resolved` に記録します。
  * サイドバー利用時は **`s2j-source-list` v2.0.14以降** を前提とします (SwiftUI の選択警告を修正。詳細は [dependency_updates.md](dependency_updates.md))。
  * ローカル Swift lint: `npm run lint:swift` (`xcode:generate` → `lint:maintenance-app-group` → SwiftLint / SwiftFormat → [`lint-periphery.sh`](../scripts/lint-periphery.sh))。swiftly の PATH に左右されないよう Xcode toolchain を固定。CI は [dependency_updates.md §Periphery](dependency_updates.md#periphery-ローカル-vs-ci) / `swift-quality.yml`。
  * リリース補助: [`release-milestones.sh`](../scripts/release-milestones.sh)、[`release-commit-lib.sh`](../scripts/release-commit-lib.sh) 系 — [dependency_updates.md §リリース用補助](dependency_updates.md#リリース用補助スクリプト-xcodeproj--追跡パス)。
  * ローカライズ: `CozyBrewL10n` + `Resources/{en,ja}.lproj/Localizable.strings` (CozyBrewUIComponents)。実行時は `Locale.preferredLanguages` と framework の `bundle.localizations` を突き合わせて解決。アプリケーション `Info.plist` は `CFBundleLocalizations` (`en`,`ja`)。正本は [security_spec.md §4.1](security_spec.md#41-ローカライズ-security_specs4-1)。

---

## 2. 主要コンポーネント (ディレクトリ構造) `{@architecture:s2}`

```
`s2j-cozy-brew`/
├─ LICENSE
├─ README.md
├─ Package.swift  # Swift Package 定義
├─ Package.resolved  # 依存関係解決結果
├─ package.json
├┬─ docs/  # ドキュメント類
│├─ apple-developer-app-group-setup.md
│├─ architecture.md
│├─ brew_integration_spec.md
│├─ brew-vulns-spec.md
│├─ dependency_updates.md
│├─ design_spec.md
│├─ maintenance-sharing-spec.md
│├─ models_spec.md
│├─ overview.md
│├─ security_spec.md
│├─ SPEC_STRUCTURE.md
│├─ SPEC.md  # 実装状況サマリ・Backlog 等
│├─ specs.md  # 仕様の起点
│├─ status.md
│├─ ux_flows_spec.md
│├─ workspace_shell_spec.md
│└─ testing_spec.md
├┬─ scripts/
│├─ apply-heading-tags.py  # `docs/` + `docs_mod/` を rglob (`npm run docs:heading-tags`)
│├─ install-applications.sh
│├─ release-milestones.sh
│├─ spm-pin-diff.sh
│├─ swift-deps.sh
│├─ sync-app-version.mjs
│├─ test-local_macOS.sh
│├─ test-local.sh
│└─ verify-maintenance-app-group.sh
├┬─ s2j-cozy-brew.xcodeproj  # Xcode プロジェクト (XcodeGen で生成済み)
│├─ project.pbxproj
│└┬─ project.xcworkspace/
│　├─ contents.xcworkspacedata
│　├── xcuserdata/
│　└┬─ xcshareddata/
│　　├─ WorkspaceSettings.xcsettings
│　　├┬─ swiftpm/
│　　│├─ Package.resolved
│　　│└─ configuration/
│　　└┬─ xcschemes/
│　　　└─ CozyBrewApp.xcscheme
├┬─ CozyBrewApp/  # アプリケーション・プロジェクト (SwiftUI App Target `CozyBrew.app`)
│├─ CozyBrewApp.entitlements  # アプリケーション・リソース
│├─ ContentView.swift  # ルートビュー
│├─ CozyBrewAbout.swift  # S2J `AboutView` 用本文・リソース名
│├─ CozyBrewAboutHostView.swift  # S2J `AboutView` / `AboutHeaderOptions` のホスト (`import S2JAboutWindow`)
│├─ CozyBrewApp.swift  # アプリケーション・エントリーポイント (Homebrew 未検出時のインストール・フロー含む)
│├─ SingleInstanceLaunchGuard.swift  # 二重起動時は既存インスタンスを前面化
│├─ Info.plist  # アプリケーション・リソース (`LSMultipleInstancesProhibited`)
│├┬─ Resources/
││├─ ACKNOWLEDGEMENTS.md
││├─ ACKNOWLEDGEMENTS.notice.json  # oss-notice ボイラープレート (ADR-008 D4)
││├─ AppIcon-source.jpg
││└─ LICENSE.txt
│└┬─ Assets.xcassets/  # アプリケーション・リソース
│　├┬─ AppIcon.appiconset/
│　│└─ Contents.json
│　└─ Contents.json
├┬ Sources/  # Swift Package ソースコード
│├┬─ CozyBrewCore/  # コア・モジュール (brew バイナリ検出、プロセス実行、インストーラ)
││├─ BrewBinaryLocator.swift  # brew バイナリ検出 (Apple Silicon/Intel 対応)
││├─ BrewInstaller.swift  # Homebrew インストール補助
││├─ BrewProcess.swift  # 非同期 brew コマンド実行ラッパー
││├─ BrewResult.swift  # 実行結果の型定義
││└─ S2JMaintenanceStoreExport.swift
│├┬─ CozyBrewService/  # サービス・モジュール (モデル、ViewModel、キャッシュ)
││├─ BrewCache.swift
││├─ BrewCaskTerminalFallback.swift
││├─ BrewCatalog.swift
││├─ BrewCatalogAPIParsing.swift
││├─ BrewDoctorParser.swift
││├─ BrewEnvironmentInfo.swift
││├─ BrewFormulaeAPIClient.swift
││├─ BrewGitHubReadmeFetcher.swift
││├─ BrewInfoTextParser.swift
││├─ BrewMaintenanceSnapshotCoordinator.swift
││├─ BrewManager.swift
││├─ BrewManager+MaintenanceAndSecurity.swift
││├─ BrewManager+PackageInfo.swift
││├─ BrewManager+TapAndMigration.swift
││├─ BrewManager+CatalogBadge.swift
││├─ BrewOperationHistory.swift
││├─ BrewTapInfo.swift
││├─ BrewUserMessage.swift
││├─ BrewVulnsModels.swift
││├─ BrewVulnsParser.swift
││├─ BrewVulnsSummary.swift
││├─ CakebrewMigration.swift
││├─ CozyBrewAppSettings.swift
││├─ FormulaDecoding.swift
││├─ JSONLenient.swift
││├─ Models.swift
││└─ PackageText.swift
│└┬─ CozyBrewUIComponents/  # UI コンポーネント・モジュール
│　├─ Resources/  # en/ja Localizable.strings
│　├─ BrewAlertView.swift  # エラー表示
│　├─ BrewEnvironmentView.swift  # ナビ通知 + `BrewEnvironmentDetailView` (Homebrew 環境 read-only)
│　├─ BrewOperationOverlay.swift  # Upgrade 等のオーバーレイ
│　├─ BrewTerminalLauncher.swift
│　├─ BrewUpgradeTerminalFallbackView.swift
│　├─ CozyBrewL10n.swift  # ローカライズ
│　├─ CozyBrewSettingsView.swift  # Settings (⌘,、`CozyBrewAppSettings`)
│　├─ InstallFlowView.swift  # Install 確認シート
│　├─ InstallProgressView.swift  # インストール進捗表示
│　├─ MainWindowView.swift  # アプリケーション chrome (移行シート、一括 Upgrade 等)
│　├─ MainWorkspaceShell.swift  # `NavigationSplitView` + ツールバー Refresh
│　├─ BrewWorkspaceDetail.swift / BrewWorkspaceProviding.swift / BrewWorkspacePanes.swift
│　├─ BrewWorkspaceContext.swift / BrewWorkspaceSection.swift (`SidebarItem`)
│　├─ WorkspaceSharedUI.swift / WorkspaceSearchEnvironment.swift
│　├─ SourceListCountBadgeFormat.swift  # サイドバー件数バッジ (大きい値の圧縮)
│　├─ PackageDetailView.swift  # パッケージ詳細 (`brew info` セクション + README / caveats)
│　├─ PackageRowView.swift  # パッケージ一覧の行表示
│　├─ PackageUpgradeFailurePanel.swift  # Upgrade 失敗 UI (行下)
│　├─ ProductShouldViews.swift  # History 一覧・Cakebrew 移行シート
│　└─ S2JSourceListAdapter.swift  # S2J Source List 橋渡し (サイドバー)
└┬─ Tests/
　├─ CozyBrewCoreTests/
　├─ CozyBrewServiceTests/
　├─ CozyBrewUIComponentsTests/
　├─ CozyBrewUITests/
　└─ Fixtures/
```

**依存パッケージ** (Package.swift で定義)
* `s2j-about-window` - About ウィンドウ実装用 (GitHub から取得)
* `s2j-source-list` - サイドバー実装用 (GitHub から取得)
* `s2j-maintenance-store` (GitHub から取得)

---

## 3. コンポーネント責務の概要 `{@architecture:s3}`

### 3.1. マイグレーションと互換性 / Cakebrew からの留意点 `{@architecture:s3-1}`

* Cakebrew は Objective-C / AppKit 実装です。そのため、UI ロジックをそのまま移植せず、**概念 (機能) を再解釈** して SwiftUI に適した状態駆動の設計に変換します。
* Cakebrew のコード (Objective-C) でのライセンス、リソース (アイコン、翻訳) を確認し、再利用条件を満たします。
* Cakebrew の preferences やインストール履歴を引き継ぐ場合:
  * 初回起動時に `~/Library/Preferences/com.brunophilipe.Cakebrew.plist` を検出し、`CakebrewMigrationSheet` でオプション取り込み ([ux_flows_spec §3.0](ux_flows_spec.md))。

### 3.2. About Window `{@architecture:s3-2}`

* [S2J About Window](https://github.com/stein2nd/s2j-about-window) (≥ v3.0.0) の `AboutView` を `CozyBrewAboutHostView` 経由で SwiftUI `Window(id: about-cozy-brew)` に載せます (`openWindow`、初回は画面中央)。
* アイコン・タイトル・バージョン・著作権はライブラリヘッダー。本文は `CozyBrewL10n` + 謝辞案内。**License** / **Acknowledgements** で `LICENSE.txt`、`ACKNOWLEDGEMENTS.md`、`ACKNOWLEDGEMENTS.notice.json` を表示 (About Window が `notice.*` で UI 文言を l10n)。メニュー **About S2J Cozy Brew** と同一 UI です。

### 3.3. BrewUIComponents (CozyBrewUIComponents) `{@architecture:s3-3}`

* **UI 要素**
  * `PackageRowView`: アイコン、名前、バージョン、バッジ表示 (アップデート有無)、インストール/アンインストール・ボタンを表示します。
  * `PackageDetailView`: `brew info` 情報 (Installed Versions / Options / Analytics / Recursive Runtime 含む)、依存関係、README (Markdown)、ホームページ・リンク。
  * `InstallProgressView`: ログストリーム、キャンセルボタンを表示します。
  * `BrewAlertView`: friendly error + raw log toggle を表示します。
  * `MainWindowView` → `MainWorkspaceShell`: Sidebar (S2J Source List) + `BrewWorkspaceDetail` (CLI Manager 同型の分割)。[workspace_shell_spec.md](workspace_shell_spec.md)
  * `InstallFlowView`: Install 操作の確認シート (一覧・詳細から表示)。uninstall / 単体 upgrade は直実行。
  * `BrewOperationOverlay`: Upgrade 等の blocking オーバーレイ (Cask は `passwordFriendly`)。
  * `PackageUpgradeFailurePanel` / `BrewUpgradeTerminalFallbackView`: Cask Upgrade のターミナル委譲 (一覧は対象行の直下)。

* **メインウィンドウ・ツールバー**
  * **Refresh** はサイドバーごとに分岐: Warnings → `refreshDoctorWarnings`、Environment → 環境スナップショット再取得、Security → `refreshSecuritySnapshot`、Formulae / Casks → `refreshCatalogFormulae` / `refreshCatalogCasks` (HTTP のみ)、それ以外 → `refreshApplicationState()` (`brew update` + インストール済み、Outdated、**Taps** 再取得、`isLoading`)。詳細は [brew_integration_spec.md §5.4](brew_integration_spec.md)。
  * Formulae / Casks 一覧: `CatalogPageRangeBar` + `PackageListView` (ページ分割・タブ件数・未取得時 `.task`)。
  * **Settings / Homebrew 環境 (実装済み、G6/G7):** `Settings { CozyBrewSettingsView }` (⌘,)、メインの **Environment** サイドバー (`BrewEnvironmentDetailView`、⇧⌘ E で選択)。`BrewEnvironmentFetcher` が `brew config` 等を取得 — [ux_flows_spec.md §6](ux_flows_spec.md)。

* **サイドバー**
  * `S2JSourceListAdapter` / `CozyBrewSourceListSidebar` が `S2JSourceList.SidebarView` を **`MainWorkspaceShell`** に載せます。Formulae / Casks の件数バッジは `catalogFormulaeBadgeCount` / `catalogCasksBadgeCount` + `SourceListCountBadgeFormat`。
    * トップレベル: **Warnings** → **Environment** → **Security** (固定 UUID `SidebarItemSourceListRegistry`)。
    * フェーズ2: `SourceItem.group` — Installed packages (Installed / Outdated / History) / Catalog (Formulae / Casks)。Warnings / Security は `customRowContent` でオレンジ・赤/緑バッジ。

### 3.4. CozyBrew App Target `{@architecture:s3-4}`

* **起動**
  * `LSMultipleInstancesProhibited` と `SingleInstanceLaunchGuard` (`CozyBrewApp` 起動時) で単一プロセスを担保します。検証は `npm run lint:single-instance-policy`。
* **責務**
  * アプリケーションメニュー、環境設定、アプリケーションレベルの権限設定と Info.plist を管理します。
  * ビルド設定として、配布用のコード署名 / notarize などを実施します。
  * ローカルユーザーデータの保存 (UserDefaults や App Group 選択に伴う設計) を実装します。
