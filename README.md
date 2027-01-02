# S2J CozyBrew

[![License: GPL v3](https://img.shields.io/badge/License-GPL%20v3-blue.svg)](https://www.gnu.org/)
[![Xcode](https://img.shields.io/badge/Xcode-27.2%2B-blue?logo=Xcode&logoColor=white)](https://developer.apple.com/xcode/)
[![Swift](https://img.shields.io/badge/Swift-6.3-blue?logo=Swift&logoColor=white)](https://www.swift.org)
[![macOS](https://img.shields.io/badge/macOS-15.0%2B-blue?logo=Apple&logoColor=white)](https://www.apple.com/macos/)

## Description

<!-- 
S2J CozyBrew is a modern, SwiftUI-based macOS application for managing Homebrew packages. This application has been ported from the popular [Cakebrew](https://github.com/brunophilipe/Cakebrew) project by Bruno Philipe, bringing its functionality to the SwiftUI ecosystem. It provides a user-friendly GUI for managing Homebrew packages without requiring terminal knowledge, making it accessible to users who prefer graphical interfaces.

The application offers a comprehensive set of features for managing Homebrew packages, including package listing, search, installation, uninstallation, updates, and more. It also includes a guided installation flow for users who don't have Homebrew installed yet.
 -->

S2J CozyBrew は、Homebrew パッケージを管理するためのモダンな SwiftUI ベースの macOS アプリケーションです。本アプリケーションは、Bruno Philipe 制作の人気プロジェクト [Cakebrew](https://github.com/brunophilipe/Cakebrew) から移植され、その機能を SwiftUI エコシステムにもたらしています。ターミナルの知識を必要とせず、Homebrew パッケージを管理できるユーザーフレンドリーな GUI を提供し、グラフィカルインターフェースを好むユーザーにもアクセス可能にしています。

本アプリケーションは、パッケージ一覧、検索、インストール、アンインストール、アップデートなど、Homebrew パッケージを管理するための包括的な機能セットを提供します。また、Homebrew がまだインストールされていないユーザー向けのガイド付きインストールフローも含まれています。

### [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) との関係

<!-- 
* **Role**: **S2J Cozy Brew** is a GUI specifically for **Homebrew** (ported from [Cakebrew](https://github.com/brunophilipe/Cakebrew)). **[S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager)** is a sister app for a **multi-ecosystem**-compatible CLI tool (which, in addition to npm and Composer, provides guidance for Homebrew operations without requiring you to run `brew` on its own). 
* **Common Foundation**: Both apps comply with [xcode-common-specs COMMON_SPEC](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC.md) and share libraries ([S2J Source List](https://github.com/stein2nd/s2j-source-list), [S2J About Window](https://github.com/stein2nd/s2j-about-window), and the [S2J Maintenance Store](https://github.com/stein2nd/s2j-maintenance-store) under the App Group **`group.com.s2j.maintenance`**).
* **UI Framework**: Both S2J Cozy Brew and the CLI Manager adopt the **Workspace Shell** pattern for their main windows (`MainWorkspaceShell` → sidebar + details pane — [docs/workspace_shell_spec.md](docs/workspace_shell_spec.md)). However, since Cozy Brew is a Homebrew-only system, it **does not have** a root tab (TOP / npm / Composer). 
* **Maintenance Store**: Based on the `maintenance-snapshot.json` file on the same Mac, Cozy Brew is responsible for updating **`slices.brew`**, while the CLI Manager is responsible for updating **`npm` / `composer`** (the rows are also separated on the dashboard - [docs/maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md)).
* **App Group**: Both applications require the `group.com.s2j.maintenance` entitlement (instructions: [docs/apple-developer-app-group-setup.md](docs/apple-developer-app-group-setup.md)).
 -->

* **役割分担**: **S2J Cozy Brew** は **Homebrew** 専用の GUI です ([Cakebrew](https://github.com/brunophilipe/Cakebrew) から移植されました)。**[S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager)** は、**マルチエコシステム** 対応の CLI ツール (npm / Composer に加え、`brew` を単独で実行することなく、Homebrew の操作をガイド) の姉妹アプリケーションです。
* **共通基盤**: 両アプリケーションとも [xcode-common-specs COMMON_SPEC](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC.md) に準拠しており、ライブラリを共有しています ([S2J Source List](https://github.com/stein2nd/s2j-source-list)、[S2J About Window](https://github.com/stein2nd/s2j-about-window)、App Group **`group.com.s2j.maintenance`** 配下の [S2J Maintenance Store](https://github.com/stein2nd/s2j-maintenance-store))。
* **UI フレームワーク**: S2J Cozy Brew と CLI Manager の両方とも、メインウィンドウに、**Workspace Shell** パターンを採用しています (`MainWorkspaceShell` → サイドバー + 詳細ペイン — [docs/workspace_shell_spec.md](docs/workspace_shell_spec.md))。ただし、Cozy Brew は、Homebrew 専用のシステムであるため、ルートタブ (TOP / npm / Composer) は **ありません**。
* **Maintenance Store**: 同一 Mac 上の `maintenance-snapshot.json` にもとづき、Cozy Brew は **`slices.brew`** の更新を担当し、CLI Manager は **`npm` / `composer`** の更新を担当します (ダッシュボード上でも行が分離されている - [docs/maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md))。
* **App Group**: 両アプリケーションに `group.com.s2j.maintenance` の Entitlements が必要です (手順: [docs/apple-developer-app-group-setup.md](docs/apple-developer-app-group-setup.md))。

## Features

<!-- 
* **User-friendly GUI**: You can use Homebrew (Formula / Cask) even if you don't know how to use the Terminal
* **Sidebar ([S2J Source List](https://github.com/stein2nd/s2j-source-list))**: **Warnings** (`brew doctor`) / **Environment** (`brew config`, etc.) / **Security** (`brew vulns --json`), Installed / Outdated / Taps / Formulae Catalog / Casks Catalog, **History**
* **Security**: Summary of known CVEs for installed Formulas. Sidebar badges (en/ja). Merge the “vulns” axis into `slices.brew` in the Maintenance Store ([brew-vulns-spec](docs/brew-vulns-spec.md))
* **Maintenance Store**: Share snapshots with the [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) and others via the App Group `group.com.s2j.maintenance` — External SPM [s2j-maintenance-store](https://github.com/stein2nd/s2j-maintenance-store) ([docs/maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md))
* **Custom URL**: `s2j-cozy-brew://open/security` (on the Security screen)
* **Listing and Search**: Instant filtering on the client side. Package details via `brew info` (JSON + text autocomplete: Keg / Options / Analytics / Runtime) and README (caveats / GitHub)
* **Install / uninstall / upgrade**: Can be executed from the row or detail view. **Install** can be reviewed in `InstallFlowView`. From “Outdated,” select **Upgrade All** (with confirmation)
* **Cask Fallback**: Upgrades that cannot be completed via the GUI (due to lack of `sudo` or TTY, etc.) can be delegated to the terminal via the panel below the row (Copy Command / Run in Terminal)
* **Tap Management**: Add Taps; confirmation with a summary from `brew tap-info` before untapping
* **Formulae / Casks Catalog**: JSON API for [formulae.brew.sh](https://formulae.brew.sh/). First letter **7 pages** (`A – E` …) and number of tabs, sidebar badge (total pages; large numbers are displayed in compressed format, e.g., `478K`). **Refresh** is for the catalog only (does not run `brew update`)
* **Toolbar Refresh (sidebar branch)**: Toggle processing between Warnings / Environment / Security / Formulae / Casks / Others — “Installed” items use `brew update` + re-fetch the list; the catalog uses HTTP only ([docs/brew_integration_spec.md](docs/brew_integration_spec.md) §5.4)
* **Main UI Framework**: `MainWorkspaceShell` + `BrewWorkspaceDetail` (same pattern as [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager))
* **Single Instance**: If launched twice, bring the existing window to the foreground (`LSMultipleInstancesProhibited` + `SingleInstanceLaunchGuard`)
* **Brew Not Installed**: Full-screen `BrewNotAvailableView` (official installation script can be run via opt-in)
* **Migration from Cakebrew**: Optionally import history and other data when old Cakebrew settings are detected
* **Settings…** (⌘,): Cozy Brew-specific (`CozyBrewSettingsView` — version and build number, **Homebrew Environment…** shortcut, re-import Cakebrew, save telemetry opt-in only)
* **Homebrew Environment…** (⇧⌘ E): Select **Environment** from the main sidebar (`brew config`, key paths, CozyBrew data as read-only — Copy / Finder / Terminal) — [ux_flows_spec §6](docs/ux_flows_spec.md)
* **About / License**: Display the `AboutView` from the [S2J About Window](https://github.com/stein2nd/s2j-about-window) (v3.0.12 and later) as a SwiftUI `Window` — Classic horizontal header (`classicHorizontal`), version + build number, and **GitHub Repository** (`primaryLink`). GPL / Acknowledgments are displayed offline from the bundle (`CozyBrewAbout`)
* **Localization**: English and Japanese — follows macOS **preferred language** (`CozyBrewL10n` + `Localizable.strings`. [security_spec §4.1](docs/security_spec.md)). The body text of **Warnings** is the **original English `brew doctor` output** returned by Homebrew (excluding UI labels, which are not covered by `Localizable.strings`). After updating the en file, run `npm run l10n:sync-ja`
* **Swift Package**: Reusable as `CozyBrewCore` / `CozyBrewService` / `CozyBrewUIComponents`
 -->

* **ユーザーフレンドリーな GUI**: ターミナルの知識がなくても、Homebrew (Formula / Cask) を操作できます
* **サイドバー ([S2J Source List](https://github.com/stein2nd/s2j-source-list))**: **Warnings** (`brew doctor`) / **Environment** (`brew config` 等) / **Security** (`brew vulns --json`)、Installed / Outdated / Taps / Formulae カタログ / Casks カタログ、**History**
* **Security**: インストール済み Formula の既知 CVE サマリー。サイドバーのバッジ (en/ja)。Maintenance Store の `slices.brew` に vulns 軸をマージ ([brew-vulns-spec](docs/brew-vulns-spec.md))
* **Maintenance Store**: App Group `group.com.s2j.maintenance` で [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) 等とスナップショット共有 — 外部 SPM [s2j-maintenance-store](https://github.com/stein2nd/s2j-maintenance-store) ([docs/maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md))
* **Custom URL**: `s2j-cozy-brew://open/security` (Security 画面に)
* **一覧表示と検索**: クライアント側での即時フィルタリング。`brew info` によるパッケージ詳細 (JSON + テキスト補完: Keg / Options / Analytics / Runtime) および README (caveats / GitHub)
* **Install / uninstall / upgrade**: 行または詳細ビューから実行可能。**Install** は `InstallFlowView` で確認できる。Outdated から **Upgrade All** (確認付き)
* **Cask のフォールバック**: `sudo` / TTY 不足などで GUI 完了できない Upgrade は行の下にあるパネルからターミナルに委譲 (Copy Command / Run in Terminal)
* **Tap 管理**: Tap の追加、untap 前の `brew tap-info` 要約付き確認
* **Formulae / Casks カタログ**: [formulae.brew.sh](https://formulae.brew.sh/) の JSON API。先頭文字 **7ページ** (`A – E` …) とタブ件数、サイドバーバッジ (ページ合計・大件数は `478K` 等の圧縮表示)。**Refresh** はカタログ専用 (`brew update` なし)
* **ツールバー Refresh (サイドバー分岐)**: Warnings / Environment / Security / Formulae / Casks / その他で処理を切替 — Installed 系は `brew update` + 一覧再取得、カタログは HTTP のみ ([docs/brew_integration_spec.md](docs/brew_integration_spec.md) §5.4)
* **メイン UI フレームワーク**: `MainWorkspaceShell` + `BrewWorkspaceDetail` ([S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) と同じパターン)
* **シングル・インスタンス**: 二重起動時は既存ウィンドウを前面化 (`LSMultipleInstancesProhibited` + `SingleInstanceLaunchGuard`)
* **brew 未導入**: 全画面 `BrewNotAvailableView` (opt-in で公式インストールスクリプトを実行可能)
* **Cakebrew からの移行**: 旧 Cakebrew 設定の検出時に、オプションで履歴などをインポート
* **Settings…** (⌘,): Cozy Brew 専用 (`CozyBrewSettingsView` — バージョン、ビルド番号、**Homebrew 環境…** ショートカット、Cakebrew 再取り込み、テレメトリ opt-in 保存のみ)
* **Homebrew 環境…** (⇧⌘ E): メインサイドバーの **Environment** を選択 (`brew config`、主要パス、CozyBrew データを read-only — コピー / Finder / ターミナル) — [ux_flows_spec §6](docs/ux_flows_spec.md)
* **About / License**: [S2J About Window](https://github.com/stein2nd/s2j-about-window) (v3.0.12以降) の `AboutView` を SwiftUI `Window` で表示 — クラシック横ヘッダー (`classicHorizontal`)、バージョン + ビルド番号、下段 **GitHub Repository** (`primaryLink`)。GPL / Acknowledgements はバンドルからオフライン表示 (`CozyBrewAbout`)
* **ローカライズ**: 英語・日本語 — macOS **優先言語** に追従 (`CozyBrewL10n` + `Localizable.strings`。[security_spec §4.1](docs/security_spec.md))。**Warnings** の本文は Homebrew が返す **英語の `brew doctor` 原文** (UI ラベル以外は `Localizable.strings` 対象外)。en 更新後は `npm run l10n:sync-ja`
* **Swift Package**: `CozyBrewCore` / `CozyBrewService` / `CozyBrewUIComponents` として再利用可能

## License

<!-- 
This project is licensed under the GPL v3.0 or later. For details, please refer to the [LICENSE](LICENSE) file.
 -->

本プロジェクトは GPL3.0以降ライセンスの下で提供されています。詳細は [LICENSE](LICENSE) ファイルを参照してください。

## Support and Contact

<!-- 
For support, feature requests, or bug reports, please visit the [GitHub Issues](https://github.com/stein2nd/s2j-cozy-brew/issues) page.
 -->

サポート、機能リクエスト、またはバグ報告については、[GitHub Issues](https://github.com/stein2nd/s2j-cozy-brew/issues) ページをご覧ください。

---

## Installation

### Requirements

<!-- 
* macOS v15.0 or later
* Xcode v26.5 or later
* Swift v6.3 or later
* **Homebrew** must be installed in your runtime environment (the `brew` command must be found in your PATH). Even if it is not installed, the application will launch and display the installation guide.
 -->

* macOS v15.0+
* Xcode v26.5+
* Swift v6.3+
* 実行環境に **Homebrew** (`brew` が PATH 上で検出できること)。未導入でもアプリケーションは起動し、導入ガイドを表示します

### Building from Source

<!-- 
To build the application from source:
 -->

ソースからアプリケーションをビルドするには:

<!-- 
1. Clone the repository:
 -->

1. リポジトリをクローンします:

   ```zsh
   git clone https://github.com/stein2nd/s2j-cozy-brew.git
   cd s2j-cozy-brew
   ```

<!-- 
2. Dependencies and Xcode Projects:
 -->

2. 依存関係と Xcode プロジェクト:

   ```zsh
   npm install
   npm run xcode:generate
   ```

<!-- 
3. Open it in Xcode and click Run:
 -->

3. Xcode で開いて Run:

   ```zsh
   open s2j-cozy-brew.xcodeproj
   ```

<!-- 
   Select the **CozyBrewApp** scheme, then build and run it.
 -->

   スキーム **CozyBrewApp** を選びビルド・実行します。

<!-- 
4. (Optional) Place the Release build in `/Applications`:
 -->

4. (任意) Release ビルドを **`/Applications/S2J Cozy Brew.app`** に配置 (CLI Manager と同様の製品名):

   ```zsh
   npm run install:applications:build
   ```

   CLI Manager と併用する場合は、同様に [CLI Manager の README](https://github.com/stein2nd/s2j-cli-manager#installation) に従い **`S2J CLI Manager.app`** もインストールしてください。

### Quality checks (developers)

```zsh
swift test
npm run lint:swift      # xcodegen → policies → SwiftLint / SwiftFormat → Periphery (`lint-periphery.sh`)
npm run lint:docs
npm run verify:maintenance-app-group   # 署名済みビルドで Store パス確認
```

## Usage

### First Launch

<!-- 
When you launch S2J Cozy Brew for the first time, the application checks to see if Homebrew is installed on your system. If Homebrew is not found, a guided installation process will appear to help you install Homebrew safely.
 -->

S2J Cozy Brew を初めて起動すると、アプリケーションはシステムに Homebrew がインストールされているか確認します。Homebrew が見つからない場合、Homebrew を安全にインストールするためのガイド付きインストールフローが表示されます。

### Managing Packages

<!-- 
If Homebrew is installed and detected:
 -->

Homebrew がインストールされ、検出されると:

<!-- 
* **Sidebar**: Switch between sections to view lists. Under **Warnings**, you can view the results of `brew doctor` (text is in the original English); under **Security**, you can view vulnerability scans; and under **History**, you can check the history of operations such as install, upgrade, and tap.
* **Search**: Filter by name in the list (instant search). The search bar is hidden when viewing details.
* **Actions**: From a row or the details view, you can perform Install (confirmation dialog), uninstall, or upgrade. In the “Outdated” section, **Upgrade All** is also available.
* **Details**: Dependencies, supplementary sections for `brew info`, and README. The **Refresh** button in the toolbar reloads data based on the selected sidebar (for “Installed” views, this uses `brew update`; for the Formulae/Cask catalog, it uses the API only). 
* **Formulae / Casks**: When in list view, the catalog is fetched first. You can switch between alphabetical pages using the catalog bar.
* **Settings & Diagnostics**: **Settings…** (⌘,) opens the application settings. **Homebrew Environment…** (⇧⌘ E) selects the **Environment in the main sidebar** (edit via Terminal using `brew config`, etc.). **About S2J Cozy Brew** opens the About screen (version/build, GitHub, License/Acknowledgments).
 -->

* **サイドバー**: セクションを切り替えてリストを表示します。**Warnings** で `brew doctor` の結果 (本文は英語原文)、**Security** で脆弱性スキャン、**History** で install / upgrade / tap 等の操作履歴を確認できます。
* **検索**: リスト上で名前フィルター (入力即時)。詳細表示中は検索バーを隠します。
* **操作**: 行または詳細ビューから、Install (確認ダイアログ) / uninstall / upgrade を実行できます。Outdated では **Upgrade All** も利用できます。
* **詳細**: 依存関係、`brew info` 補足セクション、README。ツールバー **Refresh** は選択中サイドバーに応じて再取得します (Installed 系では `brew update`、Formulae / Casks カタログでは API のみ)。
* **Formulae / Casks**: リスト表示時に、カタログを最初に取得します。カタログバーでアルファベット順のページを切り替えることができます。
* **設定・診断**: **Settings…** (⌘,) でアプリケーション設定。**Homebrew 環境…** (⇧⌘ E) は **メインサイドバーの Environment** を選択 (`brew config` 等、編集はターミナル)。**About S2J Cozy Brew** で About 画面が開きます (バージョン・ビルド、GitHub、License / Acknowledgements)。

<!-- 
For implementation details, see [docs/overview.md](docs/overview.md) §2.1, [docs/status.md](docs/status.md), [docs/ux_flows_spec.md](docs/ux_flows_spec.md), and [docs/workspace_shell_spec.md](docs/workspace_shell_spec.md). The [CHANGELOG](CHANGELOG.md) serves as the official record of changes in released and development versions (including release **1.1.2** — main integration of Environment, the Catalog Refresh branch, and the separation of Workspace Shell into `unreleased`, among others).
 -->

実装の詳細は [docs/overview.md](docs/overview.md) §2.1、[docs/status.md](docs/status.md)、[docs/ux_flows_spec.md](docs/ux_flows_spec.md)、[docs/workspace_shell_spec.md](docs/workspace_shell_spec.md) を参照してください。リリース済みバージョン・開発中の変更は [CHANGELOG](CHANGELOG.md) を正本とします (配布バージョン **1.1.2** — Environment のメイン統合、カタログ Refresh 分岐、`unreleased` に Workspace Shell 分割など)。

## Development

### Project Structure

<!-- 
This project follows a hybrid structure that includes both a Swift package and an Xcode app target:
 -->

このプロジェクトは、Swift Package と Xcode App Target の両方を持つハイブリッド構造に従っています:

<!-- 
* `Sources/` — Swift Package source code
   * `CozyBrewCore/` — `brew` binary detection, asynchronous `BrewProcess`, installation assistance when not installed, `S2JMaintenanceStore` re-export
   * `CozyBrewService/` — `BrewManager`, models, cache, doctor / vulns / catalog APIs, Maintenance snapshot integration, operation history, environment snapshots (`BrewEnvironmentInfo`), `CozyBrewAppSettings`
   * `CozyBrewUIComponents/` — `MainWindowView` (chrome) / `MainWorkspaceShell` / `BrewWorkspaceDetail`, etc., Install flow, detail and failure UI, `CozyBrewSettingsView` / `BrewEnvironmentDetailView`, `SourceListCountBadgeFormat`, en/ja resources 
* `CozyBrewApp/` — SwiftUI `@main` (`WindowGroup` + `Settings` + `About` `Window`), `SingleInstanceLaunchGuard`, `CozyBrewAbout` + `CozyBrewAboutHostView` (L10n body text and acknowledgments, S2J `AboutView`, `primaryLink`, License / Acknowledgments / **`.notice.json`** resource names)
* `scripts/install-applications.sh` — Build the `CozyBrewApp.app` release, then install it to `/Applications/S2J Cozy Brew.app` (`npm run build:release` / `install:applications*`. After completion, run `refresh-committed-xcodeproj`)
* `scripts/apply-heading-tags.py` — Applies heading tags to `docs/**` / `docs_mod/**` (`npm run docs:heading-tags`)
* `scripts/lint-periphery.sh` — Periphery (`npm run lint:periphery`. Fixed Xcode toolchain / IndexStore. [`.periphery.yml`](.periphery.yml) — [dependency_updates §Periphery](docs/dependency_updates.md))
* `scripts/swift-deps.sh` — SPM’s `swift:ncu*` / `swift:install` (`xcrun swift`, synchronizes Xcode `Package.resolved` from `project.yml`, reference line for `latest tag` — [dependency_updates §Display Examples](docs/dependency_updates.md#swiftncu-display-examples-branch-main))
* `scripts/release-milestones.sh` / `release-commit-lib.sh` / `refresh-committed-xcodeproj.sh` / `check-release-working-tree.sh` — Release milestones and Git tracking paths ([dependency_updates §Release Support](docs/dependency_updates.md))
* `scripts/verify-maintenance-app-group.sh` — App Group entitlements / container verification (`npm run verify:maintenance-app-group`)
* `scripts/verify-single-instance-policy.sh` — Source code verification for the single-process policy (`npm run lint:single-instance-policy`)
* `scripts/sync-localizable-strings.py` — Synchronize keys from `en.lproj` to `ja.lproj` (`npm run l10n:sync-ja` / `l10n:check-ja`)
* `scripts/link-spm-path-packages-for-ack.mjs` — rsync `path:` SPM packages to checkouts for Acknowledgments (at the start of `ack:generate*`)
* `scripts/sync-ack-host-from-package.mjs` — Synchronize host lines for Acknowledgments Components to `package.json`
* `scripts/trace-ack-sbom.mjs` and others — Acknowledgements SBOM trace (`npm run ack:trace-sbom*`. [ack-sbom-license-trace.md](docs/ack-sbom-license-trace.md))
* `Tests/` — `CozyBrewCoreTests` / `CozyBrewServiceTests` / `CozyBrewUIComponentsTests` / `CozyBrewUITests` (XCUITest is local)
* `docs/` — Specifications and status ([docs/specs.md](docs/specs.md) index, [docs/status.md](docs/status.md), [docs/workspace_shell_spec.md](docs/workspace_shell_spec.md), [docs/SPEC.md](docs/SPEC.md))
* `Package.swift` / `Package.resolved` — SPM (Dependencies: [s2j-maintenance-store](https://github.com/stein2nd/s2j-maintenance-store), `s2j-source-list`, `s2j-about-window`)
* `project.yml` — XcodeGen (Generate `s2j-cozy-brew.xcodeproj` with `npm run xcode:generate`)
* `package.json` — Official version numbers (`version` / `buildNumber`), npm scripts for linting, testing, and release
 -->

* `Sources/` — Swift Package ソースコード
  * `CozyBrewCore/` — `brew` バイナリ検出、非同期 `BrewProcess`、未導入時インストール補助、`S2JMaintenanceStore` 再エクスポート
  * `CozyBrewService/` — `BrewManager`、モデル、キャッシュ、doctor / vulns / カタログ API、Maintenance スナップショット連携、操作履歴、環境スナップショット (`BrewEnvironmentInfo`)、`CozyBrewAppSettings`
  * `CozyBrewUIComponents/` — `MainWindowView` (chrome) / `MainWorkspaceShell` / `BrewWorkspaceDetail` 等、Install フロー、詳細・失敗 UI、`CozyBrewSettingsView` / `BrewEnvironmentDetailView`、`SourceListCountBadgeFormat`、en/ja リソース
* `CozyBrewApp/` — SwiftUI `@main` (`WindowGroup` + `Settings` + About の `Window`)、`SingleInstanceLaunchGuard`、`CozyBrewAbout` + `CozyBrewAboutHostView` (L10n 本文・謝辞案内、S2J `AboutView`、`primaryLink`、License / Acknowledgements / **`.notice.json`** リソース名)
* `scripts/install-applications.sh` — Release `CozyBrewApp.app` のビルド、`/Applications/S2J Cozy Brew.app` への `ditto` (`npm run build:release` / `install:applications*`。完了後 `refresh-committed-xcodeproj`)
* `scripts/apply-heading-tags.py` — `docs/**` / `docs_mod/**` 見出しタグ (`npm run docs:heading-tags`)
* `scripts/lint-periphery.sh` — Periphery (`npm run lint:periphery`。Xcode toolchain / IndexStore 固定。[`.periphery.yml`](.periphery.yml) — [dependency_updates §Periphery](docs/dependency_updates.md))
* `scripts/swift-deps.sh` — SPM の `swift:ncu*` / `swift:install` (`xcrun swift`、`project.yml` から Xcode `Package.resolved` 同期、`latest tag` 参考行 — [dependency_updates §表示例](docs/dependency_updates.md#swiftncu-の表示例-branch-main))
* `scripts/release-milestones.sh` / `release-commit-lib.sh` / `refresh-committed-xcodeproj.sh` / `check-release-working-tree.sh` — リリース・マイルストーンと Git 追跡パス ([dependency_updates §リリース用補助](docs/dependency_updates.md))
* `scripts/verify-maintenance-app-group.sh` — App Group entitlements / コンテナ確認 (`npm run verify:maintenance-app-group`)
* `scripts/verify-single-instance-policy.sh` — 単一プロセス契約のソース検証 (`npm run lint:single-instance-policy`)
* `scripts/sync-localizable-strings.py` — `en.lproj` → `ja.lproj` キー追随 (`npm run l10n:sync-ja` / `l10n:check-ja`)
* `scripts/link-spm-path-packages-for-ack.mjs` — `path:` SPM を Acknowledgements 用 checkouts に rsync (`ack:generate*` の先頭)
* `scripts/sync-ack-host-from-package.mjs` — Acknowledgements Components のホスト行を `package.json` に同期
* `scripts/trace-ack-sbom.mjs` 他 — Acknowledgements SBOM トレース (`npm run ack:trace-sbom*`。[ack-sbom-license-trace.md](docs/ack-sbom-license-trace.md))
* `Tests/` — `CozyBrewCoreTests` / `CozyBrewServiceTests` / `CozyBrewUIComponentsTests` / `CozyBrewUITests` (XCUITest はローカル)
* `docs/` — 仕様・状態 ([docs/specs.md](docs/specs.md) 索引、[docs/status.md](docs/status.md)、[docs/workspace_shell_spec.md](docs/workspace_shell_spec.md)、[docs/SPEC.md](docs/SPEC.md))
* `Package.swift` / `Package.resolved` — SPM (依存: [s2j-maintenance-store](https://github.com/stein2nd/s2j-maintenance-store)、`s2j-source-list`、`s2j-about-window`)
* `project.yml` — XcodeGen (`npm run xcode:generate` で `s2j-cozy-brew.xcodeproj` を生成)
* `package.json` — バージョン番号正本 (`version` / `buildNumber`)、lint / テスト / リリース用 npm スクリプト

### Setting Up Development Environment

<!-- 
To set up the development environment for this project:
 -->

このプロジェクトの開発環境をセットアップするには:

<!-- 
1. Clone the repository:
 -->

1. リポジトリをクローンします:

   ```zsh
   git clone https://github.com/stein2nd/s2j-cozy-brew.git
   cd s2j-cozy-brew
   ```

<!-- 
2. Install the dependencies:
 -->

2. 依存関係をインストールします:

   ```zsh
   npm install
   ```

<!-- 
3. Create an Xcode project:
 -->

3. Xcode プロジェクトを生成します:

   ```zsh
   xcodegen generate
   ```

<!-- 
4. Open the project in Xcode:
 -->

4. Xcode でプロジェクトを開きます:

   ```zsh
   open s2j-cozy-brew.xcodeproj
   ```

<!-- 
5. Build the project:
 -->

5. プロジェクトをビルドします:

   ```zsh
   swift build
   ```

<!-- 
6. Run the test:
 -->

6. テストを実行します:

   ```zsh
   npm run test:local:macOS
   # or
   swift test
   ```

### Building and Testing

```zsh
swift build
swift test
swift test --enable-code-coverage
```

<!-- 
Daily quality checks (similar to CI's `swift-quality` / `docs-lint`):
 -->

日常の品質チェック (CI の `swift-quality` / `docs-lint` に近い):

```zsh
npm run lint:docs          # README / CHANGELOG / docs (textlint)
npm run lint:swift         # xcodegen → App Group (Main) → Single Process → SwiftLint → SwiftFormat → lint-periphery.sh
npm run swift:pin-diff     # Package.resolved の pin 差分 (Cursor 補助)
npm run l10n:check-ja      # en / ja Key matches in Localizable.strings
npm run l10n:sync-ja       # Align “ja” with the structure of “en” (use English placeholder names for new keys)
npm run verify:maintenance-app-group   # Local: Signed .app and Group container (optional)
npm run version:check      # Are the versions and builds of `package.json` and Xcode synchronized?
npm run build:release      # Build only the Release version in build/DerivedData
npm run install:applications:build   # Copy Release to /Applications/S2J Cozy Brew.app
npm run install:applications:build:clean   # Build and Clone After Deleting DerivedData
```

<!-- 
* **CI**: Run `swift test`, documentation linting, and `lint:swift` / `version:check` using GitHub Actions ([docs/testing_spec.md](docs/testing_spec.md))
* **XCUITest**: `CozyBrewUITests` is for local macOS testing (not integrated into CI)
* Batch script: `npm run test:local:macOS` or `./scripts/test-local_macOS.sh`
 -->

* **CI**: GitHub Actions で `swift test`、ドキュメント lint、`lint:swift` / `version:check` を実行 ([docs/testing_spec.md](docs/testing_spec.md))
* **XCUITest**: `CozyBrewUITests` は macOS ローカル向け (CI 未組込み)
* 一括スクリプト: `npm run test:local:macOS` または `./scripts/test-local_macOS.sh`

### Updating Dependency Modules

<!-- 
npm (documentation lint) and SPM ([S2J Maintenance Store](https://github.com/stein2nd/s2j-maintenance-store), `s2j-source-list`, `s2j-about-window`) and release milestones are documented in [docs/dependency_updates.md](docs/dependency_updates.md), which serves as the official reference. For information on signatures, Release CodeSign, `xcodegen`, and App Groups, please refer to the same document and [docs/apple-developer-app-group-setup.md](docs/apple-developer-app-group-setup.md).
 -->

npm (ドキュメント lint) と SPM ([S2J Maintenance Store](https://github.com/stein2nd/s2j-maintenance-store)、`s2j-source-list`、`s2j-about-window`) の手順、リリース・マイルストーンは [docs/dependency_updates.md](docs/dependency_updates.md) が正本です。署名、Release CodeSign、`xcodegen`、App Group は同ドキュメントおよび [docs/apple-developer-app-group-setup.md](docs/apple-developer-app-group-setup.md) を参照してください。

**SPM:**

```zsh
npm run swift:ncu          # pin vs main / from: (shows latest tag; exit 1 if behind main)
npm run swift:ncu:update   # Update → install (Package.resolved / Xcode workspace)
npm run swift:install      # resolve + Copy Package.resolved to the workspace
npm run swift:pin-diff     # Package.resolved diff summary
npm run xcode:generate     # Still required even after adding .swift files to Sources/
swift build
```

<!-- 
When you open the `s2j-about-window`, please verify that the `AboutHeaderOptions` / pin in the About section matches the [CHANGELOG](CHANGELOG.md) (current version is v3.0.12 series · `classicHorizontal` / build number / `primaryLink`).
 -->

`s2j-about-window` を上げたときは About の `AboutHeaderOptions` / pin が [CHANGELOG](CHANGELOG.md) とそろっているか確認してください (現行は v3.0.12系・`classicHorizontal` / ビルド番号 / `primaryLink`)。

<!-- 
**npm** (`@s2j/docs-linter`, etc.):
 -->

**npm** (`@s2j/docs-linter` 等):

<!-- 
`ncu` → `ncu -u` → `npm install` (see the documentation above for details).
 -->

`ncu` → `ncu -u` → `npm install` (詳細は上記ドキュメント)。

<!-- 
**Application Version Number**:
 -->

**アプリケーションのバージョン番号**:

<!-- 
The `version` and `buildNumber` in `package.json` are the official values (which are also synchronized with the version and build information displayed in the “About” section). Before distribution, run `npm run version:sync` (or `version:bump-build`). Follow the release checklist in [dependency_updates.md](docs/dependency_updates.md): `release:build-distribution`, **`release:check-commit-paths`**, **`release:before-tag-push`**, tag push, `gh release create`, then **`npm run release:upload-github-asset`** to attach `S2J-Cozy-Brew-<version>-macOS.zip`.
 -->

`package.json` の `version` / `buildNumber` が正本です (About のバージョン、ビルド表示とも連動)。配布前は `npm run version:sync` (または `version:bump-build`)。[dependency_updates.md](docs/dependency_updates.md) のチェックリストに従い、`release:build-distribution` → **`release:check-commit-paths`** でコミット → **`release:before-tag-push`** → タグ、`gh release create` → **`npm run release:upload-github-asset`** で GitHub Release に `.app` zip を添付します。

## Contributing

<!-- 
We welcome your contributions. Please follow these steps:
 -->

貢献をお待ちしています。下記の手順に従ってください。

<!-- 
1. Fork the repository.
2. Create a feature branch (`git checkout -b feature/amazing-feature`).
3. Commit your changes (`git commit -m 'Add some amazing feature'`).
4. Push to the feature branch (`git push origin feature/amazing-feature`).
5. Open a Pull Request.
 -->

1. リポジトリをフォークしてください。
2. 機能ブランチを作成してください (`git checkout -b feature/amazing-feature`)。
3. 変更をコミットしてください (`git commit -m 'Add some amazing feature'`)。
4. 機能ブランチにプッシュしてください (`git push origin feature/amazing-feature`)。
5. Pull Request を開いてください。

<!-- 
*For detailed information, please refer to the [docs/SPEC.md](docs/SPEC.md) file.*
 -->

*詳細な情報については、[docs/SPEC.md](docs/SPEC.md) ファイルを参照してください。*

## Contributors & Developers

<!-- 
**"S2J CozyBrew"** is open-source software. The following individuals have contributed to this project:
 -->

**"S2J CozyBrew"** はオープンソース・ソフトウェアです。下記の皆様がこのプロジェクトに貢献しています。

<!-- 
* **Developer**: Koutarou ISHIKAWA
 -->

* **開発者**: Koutarou ISHIKAWA

## Acknowledgments

<!-- 
* Based on [Cakebrew](https://github.com/brunophilipe/Cakebrew) by Bruno Philipe
* Integrates with the sister app [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) and the S2J shared library and Maintenance Store
* Built with SwiftUI and Swift Package Manager
 -->

* Bruno Philipe 制作 [Cakebrew](https://github.com/brunophilipe/Cakebrew) をもとに作成
* 姉妹アプリケーション [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) と S2J 共通ライブラリ、Maintenance Store で連携
* SwiftUI および Swift Package Manager で構築
