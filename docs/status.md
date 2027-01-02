# S2J CozyBrew — 実装状況

| 項目 | 内容 |
| --- | --- |
| 最終更新 | 2026-12-18 |
| アプリケーションバージョン (正本) | `package.json` → **1.2.3** (build **10**) — [CHANGELOG 1.2.3](../CHANGELOG.md#123---2026-12-18)。直前の配布タグ [v1.2.2](https://github.com/stein2nd/s2j-cozy-brew/releases/tag/v1.2.2) |
| Acknowledgements / OSS Notice | fork Syft + `@s2j/acknowledgements` **^0.5.2** — [ack-sbom-license-trace.md](ack-sbom-license-trace.md) |
| SPM pin (`main`) | `s2j-source-list` **c87b2e2**、`s2j-about-window` **2944fd6**、`s2j-maintenance-store` **cd5093c** ([`Package.resolved`](../Package.resolved)) |

---

## 概要 `{@status:s-h001}`

本ドキュメントは **現時点の実装スナップショット** を一ヵ所で確認するための索引です。細部の根拠、算出式、Backlog 全文は持ちません。

## 目的 `{@status:s-h002}`

* モジュール別の完了度と、**今フォーカスすべき未了** を短時間で把握する。
* **100% 完了条件チェックリスト** で Must / Should を `[x]` / `[ ]` として追跡する。
* 仕様書・コードを開く前の「どこまでできているか」の入口にする。

## 非目的 `{@status:s-h003}`

* タスク本文、受け入れ条件、brew コマンド契約の定義 (各 spec / `SPEC.md` の役割)。
* 完了した initiative の長期アーカイブ (必要なら `CHANGELOG.md` と Git tag を参照)。

## 正本との関係 `{@status:s-h004}`

| トピック | 正本 |
| --- | --- |
| 完了率の定義・カテゴリー表・品質評価 | [SPEC.md §11](SPEC.md#114-実装完了率) |
| Backlog、ロードマップ | [SPEC.md §12](SPEC.md#12-backlog) |
| プロダクトゴール vs 現行実装 | [overview.md §2.1.1](overview.md#211-現行ビルドでできること--まだのこと) |
| UX の現状と目標 | [ux_flows_spec.md §3](ux_flows_spec.md#30-現行実装-2026-11-22-時点) |
| `brew vulns`、Security (#22) | [brew-vulns-spec.md](brew-vulns-spec.md) |
| Maintenance Store、他アプリケーション連携 (#21) | [maintenance-sharing-spec.md](maintenance-sharing-spec.md) |
| #21/#22実装順 (P0– P5) | [docs_mod/README.md](../docs_mod/README.md)、[maintenance-sharing-spec §8](maintenance-sharing-spec.md) |
| バージョン番号、リリース手順 | [dependency_updates.md](dependency_updates.md) |
| SPM SBOM / License、Copyright トレース | [ack-sbom-license-trace.md](ack-sbom-license-trace.md) |

**運用:** マイルストーン完了や完了率の再計算のたびに本ファイルの **最終更新** と下表を更新し、詳細は [SPEC.md §11](SPEC.md) と同期する。

**完了条件列:** 100% 到達用チェックリスト。`[x]` = 満たし済み、`[ ]` = 未。各§のアンカーが正本。実装％は当該§の `[x]` 数 ÷ 全項目数 ([§ゲート外](#status-gates) を除く)。

## 機能一覧 `{@status:s-h005}`

| 機能名 | 実装済み/未実装 | 実装％ | 完了条件 (100%) |
| --- | --- | --- | --- |
| 仕様 (`docs/`) | 確定 | 100 | [§仕様・ドキュメント](#status-spec-docs) (10/10) |
| Swift Package 基盤 (Must) | 実装済み | 100 | [§SPM 基盤](#status-spm-base) (7/7) |
| CozyBrewCore (Must) | 実装済み | 100 | [§Core](#status-core) (5/5) |
| CozyBrewService (Must) | 実装済み | 100 | [§Service](#status-service) (9/9) |
| CozyBrewApp ターゲット (Must) | 実装済み | 100 | [§App ターゲット](#status-app) (8/8) |
| 日常 brew GUI (Must) | 実装済み | 100 | [§brew GUI](#status-brew-gui) (8/8) |
| CozyBrewUIComponents | 実装済み | 100 | [§UI コンポーネント](#status-ui) (10/10) |
| CI、ローカル品質 | 実装済み | 100 | [§CI・品質](#status-s-ci) (14/14) |
| ローカライズ・アクセシビリティ | 実装済み | 100 | [§ローカライズ・アクセシビリティ](#status-l10n-a11y) (4/4) |
| テストエクステンション (UI / 統合) | 実装済み | 100 | [§テスト拡張](#status-quality-ui) (4/4) |
| プロダクトゴール (Should) | 実装済み | 100 | [§プロダクト Should](#status-should-product) (7/7) |
| Maintenance Store & brew vulns (#21 / #22) | 実装済み (CozyBrew) | 100 | [§#21 / #22 P0–P5](#status-issue-21-22) (16/16) |

**Must 範囲 (上表の先頭6行):** **100%** — macOS アプリケーションとして Homebrew を GUI で日常操作できる水準。

**既存 Must+Should (v1.0.27まで):** チェックリスト **76項目中76項目** = **100%**。

**全体 (#21/#22追跡を含む):** **94項目中94項目** = **100%** ([§#21 / #22](#status-issue-21-22) 実装16件を CozyBrew 側で完了。[S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) の friend 参加は別リポジトリ。[SPEC.md §11.4](SPEC.md) のカテゴリー平均は別集計)。

## 100% 完了条件チェックリスト `{@status:s100}`

[s2j-about-window `docs/status.md`](https://github.com/stein2nd/s2j-about-window/blob/main/docs/status.md) 同型。検証は `npm run test:local:macOS` / GitHub Actions (`swift-test.yml`、`docs-lint.yml`、`swift-quality.yml`) を正本とする。

### 仕様・ドキュメント `{@status:s-h007}`

* [x] [specs.md](specs.md) 索引
* [x] [status.md](status.md) 実装状況の入口と本チェックリスト
* [x] 細分化 spec と [SPEC.md](SPEC.md) が現行実装と同期 ([overview §2.1.1](overview.md))
* [x] GitHub Actions `docs-lint.yml` (`npm run lint:docs`)
* [x] 見出しタグと `npm run docs:heading-tags`
* [x] [dependency_updates.md](dependency_updates.md) (npm / SPM、`swift:ncu` 表示例、リリース補助 `release-commit-lib` 系、fork Syft 配布チェックリスト)
* [x] [ack-sbom-license-trace.md](ack-sbom-license-trace.md) (Acknowledgements SBOM トレース、上流 vs fork 比較 **2026-12-13**)
* [x] [testing_spec.md](testing_spec.md) (テスト層、CI 範囲)
* [x] [brew-vulns-spec.md](brew-vulns-spec.md) (Issue [#22](https://github.com/stein2nd/s2j-cozy-brew/issues/22)、`brew vulns`)
* [x] [maintenance-sharing-spec.md](maintenance-sharing-spec.md) (Issue [#21](https://github.com/stein2nd/s2j-cozy-brew/issues/21)、Maintenance Store)
* [x] [workspace_shell_spec.md](workspace_shell_spec.md) (メイン UI 骨格、`MainWorkspaceShell`)

### Maintenance Store & brew vulns (Issue #21 / #22) `{@status:s-h008}`

正本: [brew-vulns-spec.md](brew-vulns-spec.md)、[maintenance-sharing-spec.md](maintenance-sharing-spec.md)。**手戻り最小化の実装順 (P0– P5)** は [docs_mod/README.md](../docs_mod/README.md) と [maintenance-sharing-spec §8](maintenance-sharing-spec.md) と対応します。

| P | maintenance §8 | 概要 |
| --- | --- | --- |
| **P0** | 手順1 | schema v1、S2J Maintenance Store 命名 |
| **P1** | 手順1–2 | vulns コア + `MaintenanceSnapshotMerger` (§2.4開発バックエンド可) |
| **P2** | 手順3 | Security UI、サイドバー |
| **P3** | 手順2–3完了 | `slices.brew` 三軸 merge |
| **P4** | 手順4 | App Group + `S2JMaintenanceStore` |
| **P5** | 手順5 | `user-state.json` (§3.4) |

**P0: 契約・型**

* [x] `MaintenanceSnapshot` / `BrewMaintenanceSlice` (schema v1) をコード化
* [x] `@_spi(S2JFriend)` + `MaintenanceSnapshotMerger` 骨格 (開発バックエンド §2.4)
* [x] `BrewVulnsSummary.make(from:)` ([brew-vulns-spec §3](brew-vulns-spec.md) 件数定義)

**P1: vulns コア + Merger**

* [x] `brew vulns --json` / `BrewVulnsParser` + フィクスチャテスト
* [x] `refreshSecuritySnapshot()` (`refreshApplicationState` から分離)
* [x] Refresh 成功時 `slices.brew` merge (doctor / outdated、vulns は null 可)
* [x] Golden: UI 件数 = `BrewVulnsSummary` = merge 後 `slices.brew.counts`

**P2: Security UI**

* [x] サイドバー **Security** + `vulnerableFormulaCount` バッジ (Warnings と混同しない)
* [x] Security 画面・ツールバー Refresh = `refreshSecuritySnapshot()` のみ

**P3: Merger 全 brew 軸**

* [x] vulns 軸の merge 接続 (`delta` / `fingerprints.vulns`)
* [x] outdated / doctor / vulns の三軸 merge 完了 ([maintenance-sharing §5.1](maintenance-sharing-spec.md))

**P4: App Group 本番ストア**

* [x] App Group Entitlement + `S2JMaintenanceStore` (friend: CozyBrew + [CLI Manager](https://github.com/stein2nd/s2j-cli-manager)) — Store は [s2j-maintenance-store](https://github.com/stein2nd/s2j-maintenance-store) **`main` 追従**、署名済みビルドに Group 反映
* [x] Public decode による `maintenance-snapshot.json` 読取
* [x] Custom URL 受信 (仮スキーム §1.1) — 少なくとも `…/open/security`
* [x] 手順・検証: [apple-developer-app-group-setup.md](apple-developer-app-group-setup.md)、`lint:maintenance-app-group` / `verify:maintenance-app-group`

**P5: user-state**

* [x] `MaintenanceUserState` / `user-state.json` R/W (§3.4)
* [x] brew 系 acknowledged + fingerprint 連携 (CozyBrew UI)

### Swift Package 基盤 (Must) `{@status:s-swift-package-must}`

正本: [architecture.md](architecture.md)、[Package.swift](../Package.swift)

* [x] `Package.swift` — macOS **15.0**、`swift-tools-version` 6.0
* [x] `Package.resolved` と Xcode 側 pin をコミット同期
* [x] `npm run swift:ncu` / `swift:ncu:update` / `swift:install` / `swift:pin-diff` ([`swift-deps.sh`](../scripts/swift-deps.sh) / [`spm-pin-diff.sh`](../scripts/spm-pin-diff.sh) — `v` 付き Git tag、Xcode `Package.resolved` 同期)
* [x] `npm run version:sync` / `version:check` / `version:bump-build`
* [x] `npm run lint:swift` (xcodegen → `lint:maintenance-app-group` → SwiftLint / SwiftFormat → [`lint-periphery.sh`](../scripts/lint-periphery.sh))
* [x] `lint:maintenance-app-group` / `verify:maintenance-app-group` ([apple-developer-app-group-setup.md](apple-developer-app-group-setup.md))
* [x] `project.yml` + `npm run xcode:generate`
* [x] 外部 SPM: `s2j-source-list` / `s2j-about-window` (`main` 追従)

### CozyBrewCore (Must) `{@status:s-cozybrewcore-must}`

正本: [brew_integration_spec.md](brew_integration_spec.md)

* [x] `BrewBinaryLocator` (Apple Silicon / Intel / `which`)
* [x] `BrewProcess` (非対話 env、`--yes`)
* [x] `BrewInstaller` (Homebrew 導入スクリプト補助)
* [x] `BrewResult`
* [x] `BrewBinaryLocatorTests` / `BrewProcessTests`

### CozyBrewService (Must) `{@status:s-cozybrewservice-must}`

正本: [models_spec.md](models_spec.md)、[SPEC.md §11.1.3](SPEC.md)

* [x] `Formula` / `Cask` / `Tap` / 一覧モデル
* [x] `BrewManager` (install / uninstall / upgrade / `update` / `refreshApplicationState` / list / outdated)
* [x] `BrewCaskTerminalFallback` / `BrewCaskTerminalFallbackTests`
* [x] `BrewCache` (TTL)
* [x] Formulae/Casks カタログ API (`BrewCatalog` / `BrewFormulaeAPIClient`)
* [x] カタログサイドバー件数 (`BrewManager+CatalogBadge`、ページ区分合計)
* [x] `BrewDoctorParser` / Warnings タブ連携
* [x] `brew services` 操作 ([brew_integration_spec.md](brew_integration_spec.md))
* [x] Service ユニットテスト (Models / Cache / Catalog / doctor 等)

### CozyBrewApp ターゲット (Must) `{@status:s-cozybrewapp-must}`

* [x] `BrewNotAvailableView` + opt-in 自動インストール ([ux_flows_spec.md](ux_flows_spec.md) §1)
* [x] About / License / Acknowledgements ([design_spec.md](design_spec.md)、`CozyBrewAboutHostView` + S2J `AboutView` + `Window(id: about-cozy-brew)`)
* [x] **ADR-008** D4表示時 l10n (手動 Pass): **2027-01-02** ローカル — システム設定 → 一般 → 言語と地域 → **アプリケーション** で **S2J Cozy Brew** を日本語 (システムデフォルト) / **English** に切替、About 本文・謝辞 (`ACKNOWLEDGEMENTS.notice.json` / `notice.*`) が追随 (`url:` SPM、`s2j-about-window` **3.1.0** 系、`/Applications/S2J Cozy Brew.app` インストールビルド)
* [x] Settings (⌘,) / Homebrew 環境 (⇧⌘ E) — G6/G7 ([ux_flows_spec.md](ux_flows_spec.md) §6)
* [x] `AppDelegate` / ウィンドウ前面表示
* [x] `AppIcon.appiconset`
* [x] `MARKETING_VERSION` / `buildNumber` → `Info.plist`
* [x] Acknowledgements 生成 (`ack:doctor` / `ack:generate`、Release `.app` 前提。[`tools.syftPath`](../ack.config.json) + fork Syft enrichment、`link-spm-path-packages-for-ack` (`path`: SPM)、ホスト行 `sync-ack-host-from-package`、比較は `ack:compare-syft-variants`、**ADR-008** ホスト検証は [ack-sbom-license-trace § checklist](ack-sbom-license-trace.md#検証チェックリスト-adr-008--cozy-brew-ホスト完了-ack-sbom-license-trace-s-adr-008-cozy-brew) **完了**)
* [x] 単一プロセス (`LSMultipleInstancesProhibited` + `SingleInstanceLaunchGuard`)

### 日常 brew GUI (Must) `{@status:s-brew-gui-must}`

正本: [ux_flows_spec.md](ux_flows_spec.md)、[overview §2.1.1](overview.md)

* [x] サイドバー6セクション (S2J Source List **フェーズ1**)
* [x] Installed / Outdated / Taps / Formulae / Casks 一覧
* [x] クライアント検索 (一覧フィルター、入力の即時反映)
* [x] 詳細表示、Installed / Outdated 照合 (`brew info` JSON + テキスト補完セクション)
* [x] 詳細表示中は検索バー非表示
* [x] install / uninstall / upgrade (行・詳細)
* [x] Cask Upgrade 失敗時のターミナル委譲 (行下 `PackageUpgradeFailurePanel`)
* [x] ツールバー Refresh — サイドバー分岐 (Warnings / Security / Formulae / Casks / その他)。Installed 系は `refreshApplicationState`、カタログは `refreshCatalog*`
* [x] `BrewOperationOverlay` (Upgrade blocking)
* [x] Formulae/Casks カタログページ分割 (タブ件数、未取得時 `.task`、カタログ専用 Refresh、`waitsForConnectivity = false`)
* [x] `brew doctor` Warnings + バッジ

### CozyBrewUIComponents `{@status:s-cozybrewuicomponents}`

* [x] `MainWindowView` → `MainWorkspaceShell` (`NavigationSplitView`、`BrewWorkspaceDetail`、カタログ・検索 — [workspace_shell_spec.md](workspace_shell_spec.md))
* [x] `S2JSourceListAdapter` / `CozyBrewSourceListSidebar`
* [x] `PackageRowView` / `PackageDetailView`
* [x] `BrewAlertView` / `InstallProgressView` (部品)
* [x] `BrewOperationOverlay`
* [x] `PackageUpgradeFailurePanel` / `BrewUpgradeTerminalFallbackView` / `BrewTerminalLauncher`
* [x] **`InstallFlowView` 本番配線** (一覧・詳細の **Install** → 確認シート → 進行/失敗) — [ux_flows_spec §3](ux_flows_spec.md)
* [x] S2J Source List **フェーズ2** (`SourceItem.group`: Installed packages / Catalog)
* [x] **Upgrade All** 確認 UI (Outdated 時ツールバー + `confirmationDialog` → `BrewManager.upgradeAll`)
* [x] `SourceListCountBadgeFormat` + `SourceListCountBadgeFormatTests`

### CI、ローカル品質 `{@status:s-ci}`

* [x] `.github/workflows/swift-test.yml` (`swift test`、release ビルド artifact)
* [x] `.github/workflows/docs-lint.yml`
* [x] `.github/workflows/swift-quality.yml` (`npm run version:check` on Ubuntu、`npm run lint:swift` on macOS)
* [x] `lint-swift`: Homebrew で xcodegen / SwiftLint / SwiftFormat、Periphery **3.8.0** は [GitHub Release](https://github.com/peripheryapp/periphery/releases) + `DYLD_LIBRARY_PATH` (Xcode `libIndexStore.dylib`)。Homebrew formula は upstream アーカイブで deprecated のため CI では使わない
* [x] `npm run test:local` / `test:local:macOS`
* [x] `npm run release:*` マイルストーン ([dependency_updates.md](dependency_updates.md) §リリース用補助)
* [x] `release:refresh-xcodeproj` / `release:check-commit-paths` ([`release-commit-lib.sh`](../scripts/release-commit-lib.sh))
* [x] `lint:periphery` → [`lint-periphery.sh`](../scripts/lint-periphery.sh) (ローカル swiftly 対策)
* [x] Acknowledgements SBOM トレース npm (`ack:trace-sbom*` 他、[ack-sbom-license-trace.md](ack-sbom-license-trace.md))
* [x] `npm run swift:pin-diff` ([`spm-pin-diff.sh`](../scripts/spm-pin-diff.sh))
* [x] `npm run swift:ncu` — [`swift-deps.sh`](../scripts/swift-deps.sh) (`main` revision 比較 + **`latest tag`** 参考行。`v` 付き Git tag 対応。[dependency_updates §表示例](dependency_updates.md#swiftncu-の表示例-branch-main))
* [x] CI で `npm run lint:swift`
* [x] CI で `npm run version:check`
* [x] `npm run lint:single-instance-policy` (`lint:swift` 内)

### ローカライズ・アクセシビリティ `{@status:s-h016}`

正本: [security_spec.md](security_spec.md)、[SPEC.md §11.3.1](SPEC.md)

* [x] `Localizable.strings` (en) — `Sources/CozyBrewUIComponents/Resources/en.lproj/Localizable.strings`
* [x] `Localizable.strings` (ja) — `Sources/CozyBrewUIComponents/Resources/ja.lproj/Localizable.strings`
* [x] 主要 UI のローカライズ適用 (`CozyBrewL10n`、サイドバー/一覧/詳細/Install/Upgrade All 等)
* [x] macOS **優先する言語** への追従 (`CFBundleLocalizations`、`CozyBrewL10n` の locale 解決 — [security_spec.md §4.1](security_spec.md#41-ローカライズ-security_specs4-1))
* [x] VoiceOver / アクセシビリティ — ツールバー、検索、一覧行、操作ボタン、オーバーレイ、Install フローに `accessibilityLabel` 等

### テストエクステンション (UI / 統合) `{@status:s-ui}`

* [x] Core / Service ユニットテスト (現状の主テスト、`BrewInfoTextParserTests` / `BrewTapInfoTests` 含む)
* [x] UI テスト (macOS) — `Tests/CozyBrewUITests/` (起動・ウィンドウスモーク、ローカル `xcodebuild test`)
* [x] brew 連携の統合テスト — `BrewServiceIntegrationTests` + [testing_spec.md](testing_spec.md) で CI 範囲を明文化
* [x] UI スナップショット — `UISnapshotRenderTests` (ビットマップ/レイアウトメトリクス、CI の `swift test`)

### プロダクトゴール (Should) `{@status:s-should}`

正本: [overview.md §2.1](overview.md) (ゴール列)

* [x] brew 未導入ユーザー向け導入 UX
* [x] 一覧・検索・ログ表示 (操作中)
* [x] GPL 系リソース (LICENSE / ACK) のバンドル表示
* [x] tap / **untap** の GUI 操作 — Taps ツールバー + コンテキストメニュー (`BrewManager.addTap` / `removeTap`)
* [x] インストール **履歴** の保持・表示 — `BrewOperationHistoryStore` + サイドバー **History**
* [x] パッケージ詳細での README (Markdown) 表示 — `brew info` caveats + GitHub README フォールバック。Keg / Options / Analytics / Runtime は `BrewInfoTextParser` 補完
* [x] untap 確認に `brew tap-info --json` 要約 (`BrewTapInfo` / `tapRemovalSummary`)
* [x] Cakebrew 設定移行 — `CakebrewMigration` 検出シート + 履歴取り込み

## ゲート外・任意 `{@status:s-h019}`

**100% 分母外** (未完了でも `Must` 100% は維持)。

| # | 内容 | 備考 |
| --- | --- | --- |
| G1 | GitHub Release への `.app` zip 添付 | ✅ 手動: `release:upload-github-asset` (notarize / CI 自動化は未実装) |
| G2 | Mac App Store 提出 | Sandbox 見直しが別途必要 |
| G3 | `brew search --json` を GUI 検索に使用 | 現状はクライアントフィルターで十分 |
| G4 | brew 未導入 UI の DEBUG 強制分岐 | [ux_flows_spec §3.4](ux_flows_spec.md) |
| G5 | 初回導入フロー (オンボーディング) | `BrewNotAvailableView` (§ ux_flows_spec §1・§6.3)。任意の初回チェックリストは未実装 |
| G6 | **A. Settings…** (Cozy Brew 専用・薄い Preferences) | ✅ `CozyBrewSettingsView` (⌘,)。[ux_flows_spec §6.1](ux_flows_spec.md) |
| G7 | **B. Homebrew 環境** (診断・`brew config` 等 read-only) | ✅ メイン **Environment** + `BrewEnvironmentDetailView`、⇧⌘ E。[ux_flows_spec §6.2](ux_flows_spec.md) |

**補足:** [§全体スナップショット](#status-s-h005) のカテゴリー平均と本チェックリストの機械集計は別集計 (Should / ゲート外を含む項数目線)。

---

## 全体スナップショット (カテゴリー別) `{@status:s-h020}`

[SPEC.md §11.4](SPEC.md#114-実装完了率) と同期 (**v1.2.3** / 2026-12-18)。完了条件の機械集計は [§100% チェックリスト](#status-s100) を参照。

| カテゴリー | 完了率 | ひと言 |
| --- | --- | --- |
| Swift Package 基盤 | 100% | SPM pin、`swift-deps.sh` (`latest tag` 行)、`lint:swift`、`release:*` + `release-commit-lib` 系 |
| CozyBrewCore | 100% | 検出・プロセス・インストーラ |
| CozyBrewService | 100% | カタログ、`brew doctor`、Maintenance merge / vulns |
| CozyBrewUIComponents | 100% | Workspace Shell、Upgrade 失敗 L10n、Catalog バッジ、Environment / Security |
| CozyBrewApp Target | 100% | **S2J Cozy Brew**、`s2j-cozy-brew.xcodeproj`、Custom URL `open/security`、単一プロセス |
| テストコード | 100% | UT + 統合 + `UpgradeFailureMessagingTests`。XCUITest はローカル |
| ローカライズ | 100% | en/ja + Cask アップグレード周辺 (残り文言は Backlog) |
| CI/CD | 100% | 三系統 workflow + ローカル `lint-periphery.sh` / `release:check-commit-paths` |
| Xcode プロジェクト | 100% | XcodeGen、`CozyBrewApp` スキーム、`npm run xcode:generate` |

**全体 (カテゴリー平均): 100%** —9区分 ([SPEC.md §11.4](SPEC.md#114-実装完了率))

---

## 機能スナップショット `{@status:s-h021}`

| 領域 | 状態 | メモ |
| --- | --- | --- |
| サイドバー (S2J Source List) | ✅ フェーズ2 | `SourceItem.group` (Installed packages / Catalog)。pin **c87b2e2** / `main` |
| カタログ Formulae/Casks | ✅ | ページ分割・キャッシュ |
| brew 一覧 / 検索 / 詳細 | ✅ | クライアント検索 |
| install / uninstall / upgrade | ✅ | 行・詳細から直実行 |
| `BrewOperationOverlay` | ✅ | Upgrade 中心の blocking UI |
| `InstallFlowView` 統合 | ✅ | 一覧・詳細の Install からシート表示 |
| Upgrade All 確認 UI | ✅ | Outdated ツールバー + 確認ダイアログ |
| brew 未導入 UX | ✅ | `BrewNotAvailableView` |
| tap / untap GUI | ✅ | Add Tap シート + untap 確認 |
| インストール履歴 | ✅ | `Application Support` 永続化 + History タブ |
| 詳細 README | ✅ | caveats / GitHub README |
| Cakebrew 移行 | ✅ | 初回検出シート (オプション) |
| About / License / Acknowledgements | ✅ | **S2J Cozy Brew**、`AboutView` L10n 本文、`ACKNOWLEDGEMENTS.md` + **`ACKNOWLEDGEMENTS.notice.json`** (**D4** 表示時 l10n。**2027-01-02** en/ja アプリケーション言語手動 Pass — 上記 Must 節。fork Syft — [ack-sbom-license-trace](ack-sbom-license-trace.md)) |
| Settings / Homebrew 環境 | ✅ | G6/G7 ([ux_flows_spec §6](ux_flows_spec.md)) |
| バージョン同期 (`version` / `buildNumber`) | ✅ | `npm run version:sync` |
| Cask アップグレード失敗意訳・ターミナル委譲 | ✅ | `CozyBrewL10n+UpgradeFailure` (v1.2.0) |
| Custom URL (Maintenance) | ✅ 一部 | `s2j-cozy-brew://open/security` ([#23](https://github.com/stein2nd/s2j-cozy-brew/issues/23) で outdated / warnings 予定) |
| GitHub Release 配布 zip | ✅ 手動 | `release:package-zip` / `release:upload-github-asset`。**1.2.3** 配布前は `release:build-distribution` → `release:check-commit-paths` ([G1](#status-gates)) |
| 開発・リリース基盤 (1.2.3) | ✅ | `lint-periphery.sh`、`release-commit-lib` 系、`swift-deps` 横展開 — [CHANGELOG 1.2.3](../CHANGELOG.md#123---2026-12-18) |
| `brew vulns` / Security (#22) | ✅ | Security タブ・`refreshSecuritySnapshot()` ([§P0–P5](#status-issue-21-22)) |
| Maintenance Store / CLI 連携 (#21) | ✅ (CozyBrew) | `S2JMaintenanceStore`、Merger、App Group ([§P0–P5](#status-issue-21-22)) |

---

## 進行中の focus (短期) `{@status:s-focus}`

[SPEC.md §12.1](SPEC.md#121-短期での改善予定-1-3ヵ月) と同期。**v1.2.3** 時点。優先は上から検討。

| # | initiative | 状態 |
| --- | --- | --- |
| 1 | Custom URL で Outdated / Warnings を開く (`open/outdated`, `open/warnings`) ([#23](https://github.com/stein2nd/s2j-cozy-brew/issues/23)) | **P0** — 現状は `s2j-cozy-brew://open/security` のみ |
| 2 | brew user-state の outdated / doctor **確認済み UI** (vulns との三軸 parity) ([#24](https://github.com/stein2nd/s2j-cozy-brew/issues/24)) | **P0** — `acknowledgeBrewVulns` のみ実装済み |
| 3 | brew 未導入 UI の手動 / DEBUG 検証手順の整備 ([ux_flows_spec §3.4](ux_flows_spec.md#34-brew-未導入環境の手動検証-開発マシンに-brew-がある場合-ux_flows_specs3-4)) | 文書のみ → [§ゲート外 G4](#status-gates) |
| 4 | Uninstall / 単体 Upgrade の確認フロー統一、ログストリーム共通化 | Backlog ([§12.1.1](SPEC.md#1211-外部パッケージ統合の完成-specs12-1-1)) |
| 5 | L10n 残り (`stringsdict`、メニューバー英語直書き、`BrewNotAvailableView` 等) | 部分完了 ([§12.1.2](SPEC.md#1212-ローカライズ-初期対応-specs12-1-2)) |
| 6 | GitHub Release への `.app` zip **CI 自動アップロード** / notarize | 手動 `release:upload-github-asset` 運用中 ([G1](#status-gates)) |
| 7 | 統合シナリオ拡充・`CozyBrewUITests` の CI 組込み | Backlog ([§12.1.4](SPEC.md#1214-テストカバレッジ向上-specs12-1-4)) |
| 8 | Acknowledgements: GPL 著作権ノイズ / `textual` 複合 SPDX の整理 | **P1** — Notice **表分裂** は Acknowledgements **v0.5.1** で解消 (**2026-12-14**、[§ focus #8](ack-sbom-license-trace.md#ack-v051--notice-表-focus-8-再生成-2026-12-14-ack-sbom-license-trace-s-ack-v0-notice-focus))。`s2j-*` 文言、`textual` MIT 化は fork P2 / 案 C |

**直近でフォーカスから外れたもの (参考):** **v1.2.3** 開発基盤 (`swift-deps` / `lint-periphery` / `release-commit`)、S2J Source List フェーズ2、`InstallFlowView` + Upgrade All、CI `swift-quality`、**brew vulns / Security** ([#22](https://github.com/stein2nd/s2j-cozy-brew/issues/22))、**Maintenance Store** ([#21](https://github.com/stein2nd/s2j-cozy-brew/issues/21)) (P0– P5完了)、Acknowledgements fork Syft トレース (**v1.2.1**)、SPM `main` 追従 (**v1.2.2**) — 詳細は [CHANGELOG](../CHANGELOG.md)。

---

## 直近までに完了したもの (参考) `{@status:s-h023}`

詳細は [CHANGELOG.md](../CHANGELOG.md) / [SPEC.md §11.1](SPEC.md) を参照。

* **v1.0.12** — S2J Source List サイドバー統合、バージョン同期スクリプト、SPM pin 更新
* About / License / Acknowledgements (バンドル連携)
* Formulae/Casks カタログ API、`brew doctor` Warnings タブ
* `package.json` 正本の Version / Build 同期 (`release:*` マイルストーン)
* GitHub Actions: Swift テスト、docs lint、`swift-quality` (`version:check` / `lint:swift`)
* **v1.0.13– v1.0.14** — Cask ターミナル委譲・行下失敗パネル、ツールバー `refreshApplicationState`、SPM pin 更新
* **v1.0.15– v1.0.17** — `swift-quality.yml` 本番運用、CI 上の Periphery 導入 (Release `3.8.0` + IndexStore、`brew install periphery` は非推奨注釈・`libIndexStore` 問題のため不採用)
* **v1.0.19– v1.0.20** — プロダクト Should、L10n、テストエクステンション、CI untap ダイアログ修正
* **v1.1.1– v1.1.3** — Catalog UX、Environment サイドバー統合、`MainWorkspaceShell` 分割、単一プロセス
* **v1.2.0** — **S2J Cozy Brew** ブランド、Maintenance / Security (#21/#22)、Cask アップグレード L10n、配布 zip 手順、Acknowledgements 同期
* **v1.2.1– v1.2.2** — fork Syft / Acknowledgements **v0.5.x**、`ack-sbom-license-trace`、SPM `main` 追従、Store pin 更新
* **v1.2.3** — `lint-periphery.sh`、`release-commit-lib` 系、`swift-deps` (SemVer tag / `latest tag` 表示)、兄弟リポ横展開 ([CHANGELOG 1.2.3](../CHANGELOG.md#123---2026-12-18))

---

## 関連リンク `{@status:s-h024}`

* [specs.md](specs.md) — 仕様書一覧
* [dependency_updates.md](dependency_updates.md) — 依存更新、`swift:ncu` 表示例、リリースチェックリスト
* [ack-sbom-license-trace.md](ack-sbom-license-trace.md) — Acknowledgements SBOM / Notice トレース、fork Syft A/B
