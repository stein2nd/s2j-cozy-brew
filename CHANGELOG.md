# S2J CozyBrew - CHANGELOG

## unreleased

## 1.4.0 - 2027-01-02

* **バージョン:** アプリケーション / `package.json` **1.4.0**
* **SPM:** `main` 追従 pin 更新 — `s2j-about-window` **1bd7952**、`s2j-maintenance-store` **e3ffe4b**、`s2j-source-list` **85dfa62** (`Package.resolved` / Xcode workspace)。`ack:generate` (**2027-01-02**)

### Added

* **Acknowledgements (ローカル `path:` SPM):** `scripts/link-spm-path-packages-for-ack.mjs` — `ack:generate*` 先頭で checkouts に rsync ミラー (`spm-checkouts` / Syft が symlink をたどらないため)。
* **About:** `CozyBrewAboutHostView.swift` — S2J `AboutView` 構成をホスト側に集約。

### Changed

* **ADR-008** D4: `ACKNOWLEDGEMENTS.notice.json` をバンドル同梱。`ack.config.json` から `pipeline.noticeLocale` を削除 (謝辞ボイラープレートは **s2j-about-window** の `notice.*` 表示時 l10n)。
* **About:** `about.acknowledgementsGuidance` を `.notice.json` / 表示時ロケールの説明に更新。
* **SPM:** `s2j-about-window` を **`url:` + `branch: main`** に戻し pin 更新 (**1bd7952** — `NoticeDisplayLocale` 等)。
* **検証 (ADR-008: D4):** **2027-01-02** ローカル — システム設定のアプリケーション言語 en/ja で About、謝辞表示が追随 (`url:`、about-window **3.1.0** 系、`/Applications` インストール)。[`docs/status.md`](docs/status.md) Must 節に記録。
* **Acknowledgements:** `ACKNOWLEDGEMENTS.md` / `.notice.json` 再生成 (`ack:generate` + `link-spm-path…` / `sync-ack-host-from-package`)。
* **開発:** ローカル monorepo では `@s2j/acknowledgements` / `@s2j/oss-notice` の `file:`、`s2j-about-window` の一時 `path:` + `link-spm-path-packages-for-ack` を利用可 (`dependency_updates` 参照)。配布 npm は registry の SemVer。
* **開発:** `.periphery.yml` — `retain_swift_ui_previews`、`retain_unused_imported_modules: [S2JAboutWindow]`、`exclude_targets: S2JMaintenanceStore`
* **開発:** `scripts/apply-heading-tags.py` — `discover_targets` (`docs/**` / `docs_mod/**` 自動走査)
* **SPM:** `swift-deps.sh` / `swift:ncu` — `path:` 依存を pins 対象外として参考表示
* **docs:** 上記 (Acknowledgements `path` ミラー、D4、Periphery、SPM `path`、謝辞 l10n) を `dependency_updates` / `SPEC` 系 / `README` 等に反映

## 1.3.0 - 2026-12-31

* **バージョン:** アプリケーション / `package.json` **1.3.0**
* **SPM:** `main` 追従 pin 更新 — `s2j-about-window` **5130ec9**、`s2j-maintenance-store` **e3ffe4b**、`s2j-source-list` **85dfa62** (`Package.resolved` / Xcode workspace)。`ack:generate` (**2026-12-31**)

### Added

* **About:** 本文を `CozyBrewL10n` + en/ja `Localizable.strings` (`about.markdown`) に移行。謝辞ボタン／生成 `ACKNOWLEDGEMENTS.md`／「ライセンス…」の案内 (`about.acknowledgementsGuidance`)

### Changed

* **Acknowledgements:** `@s2j/acknowledgements` **^0.6.0**、`@s2j/oss-notice` **^0.1.1** — [`ack.config.json`](ack.config.json) に **`pipeline.noticeLocale`: `ja`**。バンドル内 Notice の見出し・表ラベル等を日本語化 (ライセンス条文は従来どおり原文)
* **Acknowledgements:** `ACKNOWLEDGEMENTS.md` 再生成 (**2026-12-31**)
* **開発:** `@s2j/docs-linter` **^1.0.44** (`package-lock.json` 更新)

## 1.2.6 - 2026-12-20

* **バージョン:** アプリケーション / `package.json` **1.2.6**
* **SPM:** `main` 追従 pin 更新 — `s2j-about-window` **f51bc09**、`s2j-maintenance-store` **1f22440**、`s2j-source-list` **4a1ba9c** (`Package.resolved` / Xcode workspace)。`ack:generate` (**2026-12-20**)

### Added

* `scripts/sync-package-lock-version.mjs`: `package.json` の `version` を `package-lock.json` ルートバージョンに追随 (Syft / Ack)。S2J 共通・兄弟五リポに横展開の正本

### Changed

* `scripts/sync-app-version.mjs` / `sync-package-version.mjs`: `version:check` / `version:sync` から上記 lock を追随
* `docs/dependency_updates.md`: `version:check` / `version:sync` に lock ルートバージョンの説明を追記
* `package-lock.json`: ルートバージョンを **1.2.6** に同期

## 1.2.5 - 2026-12-20

* **バージョン:** アプリケーション / `package.json` **1.2.5**
* **SPM:** `main` 追従 pin 更新 — `s2j-about-window` **bdc4839**、`s2j-maintenance-store` **e4c90ba**、`s2j-source-list` **6c58589** (`Package.resolved` / Xcode workspace)。`ack:generate` (**2026-12-20**)

### Added

* `scripts/build-index-for-periphery.sh`: `.periphery.yml` に従い `COMPILER_INDEX_STORE_ENABLE=YES` で `xcodebuild build` — Periphery 用 Index Store をローカル `lint:swift` の直前に生成 (S2J 共通・兄弟リポ横展開の正本)

### Changed

* `package.json`: `lint:swift` に **`lint:build-index-for-periphery`** → `lint:periphery` の順を追加
* `docs/dependency_updates.md`: 開発スクリプト表と Periphery 節を上記フローに更新

## 1.2.4 - 2026-12-19

* **バージョン:** アプリケーション / `package.json` **1.2.4**

### Fixed

* **Acknowledgements:** fork Syft ブランチ [`s2j/gpl-appendix-copyright-marker`](https://github.com/stein2nd/syft/tree/s2j/gpl-appendix-copyright-marker) (ADR-002): GPL 付録の `one line to give the program` 直後の著者 `Copyright` 行を SBOM に載せ、`s2j-about-window` / `s2j-maintenance-store` / `s2j-source-list` の Components **Copyright** 列から FSF 行と `<year>` プレースホルダを除去。**focus #8** 文言側 ([ack-sbom-license-trace.md](docs/ack-sbom-license-trace.md))。`ack:generate` 再生成 (**2026-12-19**)

### Changed

* **SPM:** `main` 追従 pin 更新: `s2j-about-window` **2aeef0d**、`s2j-maintenance-store` **842a605**、`s2j-source-list` **eadd7dc** (`Package.resolved` / Xcode workspace)
* **LICENSE:** GPL 付録 How to Apply の `<year>  <name of author>` を `Copyright (C) 2024  Koutarou Ishikawa` に記入

## 1.2.3 - 2026-12-18

* **バージョン:** アプリケーション / `package.json` **1.2.3**
* **SPM:** `main` 追従 pin 更新 — `s2j-maintenance-store` **cd5093c**、`s2j-source-list` **c87b2e2**、`s2j-about-window` **2944fd6** (`Package.resolved` / Xcode workspace)

### Fixed

* `scripts/swift-deps.sh`: `swift:ncu` — 外部 `.package` なしリポでの誤終了 **1**、`v` 付き Git tag の `latest tag` 誤表示、`main` 最新 (`✓`) でも `latest tag` を出す (S2J 共通・兄弟リポ横展開)

### Added

* `scripts/lint-periphery.sh`: ローカル Periphery (Xcode toolchain / IndexStore 固定。swiftly PATH 衝突回避)
* `scripts/release-commit-lib.sh` / `refresh-committed-xcodeproj.sh` / `check-release-working-tree.sh`: Git 追跡の `.xcodeproj`、Ack、`Package.resolved` 等のリリース前正規化 (S2J 横展開の正本)
* `scripts/sync-package-version.mjs`: SPM **ライブラリ** 向け `version:sync` (兄弟リポ用。本リポは従来の `sync-app-version.mjs`)

### Changed

* `scripts/swift-deps.sh`: S2J 共通実装に更新 (`project.yml` から Xcode `Package.resolved` 自動同期、`xcrun swift` / `TOOLCHAINS` 解除、`swift package reset` 失敗時は `update` 続行、`SWIFT_DEPS_SKIP_RESET`)
* `scripts/release-milestones.sh` / `install-applications.sh` / `spm-pin-diff.sh`: リリースマイルストーンと `project.yml` `name:` からの Xcode `Package.resolved` 解決 (兄弟リポ同型)。`ack.config.json` がない場合は Acknowledgements / `upload-github-release` をスキップ
* `package.json`: `lint:periphery` → `lint-periphery.sh`、`release:refresh-xcodeproj` / `release:check-commit-paths`、`swift:pin-diff`
* `docs/SPEC.md` / `specs.md` / `dependency_updates.md` / `architecture.md` / `status.md` / `testing_spec.md` / `README.md`: 開発、リリース、SPM (`swift:ncu` 表示例) を仕様に反映
* `docs/dependency_updates.md`: `check` / `install` と `Package.resolved` 未生成 (依存なしリポ向け)、§リリース用補助スクリプト、`swift:ncu` 表示例 (Git tag / Releases の関係) を追記
* `docs/ack-sbom-license-trace.md`: 見出しタグ整備に伴うアンカー更新

## 1.2.2 - 2026-12-16

* **SPM:** `s2j-maintenance-store` を (v1.2.1の **v0.0.1** / `ee037e15` から) **v0.0.2** (`5ceb9dd`) に更新。`project.yml` / `Package.swift` は **`branch: main` 追従** に変更 (`revision` 固定を廃止し `swift:ncu` と他 S2J 依存と同じ運用)。friend の [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) も同方針
* **SPM:** `s2j-source-list` **51ed7e2**、`s2j-about-window` **adc717d** (`main` 追従、`Package.resolved` 更新)
* **docs:** [dependency_updates.md](docs/dependency_updates.md) / [status.md](docs/status.md) に Store の `main` 追従と現行 pin を反映。[SPEC.md](docs/SPEC.md) 完了率表の「正本版」→「正本バージョン」
* **Acknowledgements:** `@s2j/acknowledgements` **^0.5.2** — `build/DerivedData` 向け `xcode.appPath` と SPM `SourcePackages/checkouts` 解決の修正を取り込み。[`ack.config.json`](ack.config.json) に配布 `.app` パスを明記。`ACKNOWLEDGEMENTS.md` 再生成

## 1.2.1 - 2026-12-14

* **SPM:** `s2j-source-list` **f3e3a91**、`s2j-about-window` **cfe36c0** (`main` 追従)
* **Acknowledgements:** `@s2j/acknowledgements` **^0.5.1** (`collapseSpdxCopyrightTextForNoticeTables`) — `tools.syftPath` + [stein2nd/syft `s2j/notice-filesystem-enrichment`](https://github.com/stein2nd/syft/tree/s2j/notice-filesystem-enrichment) + `syft.extraArgs` で `ack:generate` ([anchore/syft](https://github.com/anchore/syft) マージ前は fork 必須 — [dependency_updates.md](docs/dependency_updates.md))
* **Acknowledgements:** `ACKNOWLEDGEMENTS.md` 再生成 (**2026-12-14**) — Acknowledgements **v0.5.1** + fork。**focus #8:** `s2j-*` の GPL 断片による Components **表行分裂を解消**；`swiftui-math` Copyright を **1セル** (`; ` 区切り)。FSF + プレースホルダ、`textual` 複合 SPDX は [ack-sbom-license-trace § focus #8](docs/ack-sbom-license-trace.md#ack-v051--notice-表-focus-8-再生成-2026-12-14-ack-sbom-license-trace-s-ack-v0-notice-focus)
* **Acknowledgements:** `textual@0.5.0` = [gonzalezreal/textual](https://github.com/gonzalezreal/textual) (**`s2j-about-window`** 経由。[Textualize/textual](https://github.com/Textualize/textual) とは別)
* **Acknowledgements:** [`ack.config.json`](ack.config.json) — `tools.syftPath`、`syft.extraArgs` (fork Notice enrichment)、`pipeline.packageOverrides` / [`ack.package-overrides.json`](ack.package-overrides.json)。fork 有効時は `textual` が Syft 先 SPDX 化で override **0行パッチ** になりうる
* **Acknowledgements:** 上流 vs fork の Notice / SBOM 比較 (**2026-12-13**) — `npm run ack:compare-syft-variants`、`(unknown)` **19→15** 行 (fork)。記録は [ack-sbom-license-trace.md](docs/ack-sbom-license-trace.md)
* **開発:** Acknowledgements SBOM トレース — `ack:trace-sbom*`、`ack:syft-ab-checkouts`、`ack:syft-extraargs-experiments`、`scripts/compare-ack-syft-variants.mjs` 他 ([ack-sbom-license-trace.md](docs/ack-sbom-license-trace.md))
* **開発:** `scripts/sync-ack-host-from-package.mjs` — `noticeProductNameRef` (`xcodegen-display-name`) 対応、ホスト Components 行の重複除去
* **開発:** `project.yml` — `defaultConfig: Release`、`REGISTER_APP_GROUPS: YES`。`onot.yaml` コメント整備 (`copyright_year: 2024`)
* **docs:** 新規 [ack-sbom-license-trace.md](docs/ack-sbom-license-trace.md) (**ADR-008** ホスト検証完了、cataloger 実験記録)。`dependency_updates.md` に fork Syft 必須、CI 注記。`status` / `specs` / `SPEC` / `README` を同期

## 1.2.0 - 2026-12-05

* **リリース:** `release:build-distribution` / `release:package-zip` / `release:upload-github-asset` — タグ付き GitHub Release に配布 zip (`S2J-Cozy-Brew-<version>-macOS.zip`) を添付する手順を [dependency_updates.md](docs/dependency_updates.md) に明記

* **バージョン:** `package.json` / アプリケーション表示バージョンを **1.2.0** に更新
* **ブランディング:** UI 正式名称を **S2J Cozy Brew** に統一 (`CFBundleDisplayName`、L10n、About、メニュー、カタログ API の User-Agent デフォルト値)
* **配布:** `/Applications/S2J Cozy Brew.app` に複製 (`install-applications.sh`、CLI Manager 同型)
* **開発:** Xcode プロジェクトを **`s2j-cozy-brew.xcodeproj`** にリネームし、旧 `CozyBrew.xcodeproj` を削除 (`project.yml` の `name:`、CLI Manager 同型)
* **L10n:** 一覧・詳細の Cask アップグレードオーバーレイ、失敗意訳、ターミナル委譲 UI を `CozyBrewL10n` + `Localizable.strings` (en/ja) に集約 — `CozyBrewL10n+UpgradeFailure`、`BrewUserMessage` は App Management URL のみ
* **テスト:** 失敗意訳の検証を `UpgradeFailureMessagingTests` (UIComponents) に移設
* **docs / README:** 失敗意訳の所在 (`CozyBrewL10n`)、開発用 `.xcodeproj` パス、[S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) との関係を反映 (`SPEC` / `testing_spec` / `ux_flows_spec` ほか)
* **Acknowledgements:** `npm run ack:generate` のあと `scripts/sync-ack-host-from-package.mjs` で Components 表のホスト行 Version (と空なら License) を `package.json` に合わせる — `ack.config.json` の `pipeline.noticeProductName` (**S2J Cozy Brew**)。[dependency_updates.md](docs/dependency_updates.md) に運用を追記
* **依存 (SPM):** `swift:ncu` / `swift:install` で main 追従を確認 — `s2j-about-window` `c923dfc`、`s2j-source-list` `83dcf0` (pin 変更なし)

## 1.1.3 - 2026-12-04

* **シェル:** `MainWindowView` を **CLI Manager 同型**に分割 — `MainWorkspaceShell`、`BrewWorkspaceDetail`、`BrewWorkspaceProvider`、`BrewWorkspacePanes`、`BrewWorkspaceContext`、`WorkspaceSharedUI` ([workspace_shell_spec.md](docs/workspace_shell_spec.md)、[xcode-common-specs COMMON_SPEC §4](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC.md))
* **Catalog UX:** `CatalogPageRangeBar` を `LazyVGrid` に変更 (`WorkspaceSharedUI`) — 件数付きチップの行折り返しを安定化
* **UX:** サイドバー Formulae / Casks バッジをページ区分件数の合計にそろえ (`BrewManager+CatalogBadge`)、`SourceListCountBadgeFormat` で10,000件超をコンパクト表示 (`478K` 等)
* **品質:** 単一プロセス — `Info.plist` の `LSMultipleInstancesProhibited`、`SingleInstanceLaunchGuard`、`npm run lint:single-instance-policy`
* **テスト:** `SourceListCountBadgeFormatTests` (UIComponents ユニット)
* **開発:** `project.yml` — UITests で `ENABLE_MODULE_VERIFIER: NO`、Scheme の重複 `CozyBrewApp.xcscheme` 整理、`CozyBrewUITests` を Scheme に追加
* **docs:** 上記を `workspace_shell_spec` / `specs.md` / `architecture` / `brew_integration_spec` / `SPEC` / `status` に反映

## 1.1.2 - 2026-12-03

* **Catalog (Formulae / Casks):** ツールバー Refresh を `refreshCatalogFormulae` / `refreshCatalogCasks` に分離 (`brew update` は行わない)。サイドバー選択時の取得に加え、カタログ未読み込み時は `PackageListView` の `.task` で初回取得を補完
* **Catalog UX:** 先頭文字ページバー (`A – E` … `6 – 0`) にタブ件数を表示 (`BrewManager.catalogFormulaeCount` / `catalogCasksCount`)
* **Catalog HTTP:** `BrewFormulaeAPIClient` で `waitsForConnectivity = false` — オフライン時に一覧がスピナーのまま止まる事象を回避
* **UX (Environment):** メインサイドバーに **Environment** を追加 (**Warnings → Environment → Security** の順)。メニュー **Homebrew 環境…** (⇧⌘ E) と Settings の同項目は独立ウィンドウを開かず、メインで Environment を選択 (`cozyBrewNavigateToEnvironment`)
* **UI:** Homebrew 環境の表示は `BrewEnvironmentDetailView` に集約。`Window(id: homebrew-environment)` と診断ハブ用 `DiagnosticsSourceListAdapter` を削除
* **ローカライズ:** `sidebar.environment` (en/ja)
* **開発:** `package.json` **1.1.2** (build: 6)
* **docs:** カタログ、Refresh 分岐に加え、Environment のメイン統合 (サイドバー順序、メニュー ⇧⌘ E、`homebrew-environment` 廃止) を `ux_flows_spec` / `architecture` / `brew_integration_spec` §5.4/§11、`SPEC` / `status` / `maintenance-sharing-spec` / `README` に反映

## 1.1.1 - 2026-12-02

* SPM pin: `s2j-about-window` → `c923dfc`、`s2j-source-list` → `83dcf0` (`main`)、`s2j-maintenance-store` → `ee037e15` (`v0.0.1` revision)
* **Maintenance Store:** 内蔵 `S2JMaintenanceStore` を削除し [s2j-maintenance-store](https://github.com/stein2nd/s2j-maintenance-store) **`v0.0.1`** (`ee037e15…`) を SPM 依存に差し替え。Merger ユニットテストは Store リポに移管。
* **ビルド (Xcode Run):** `CozyBrewApp` から外部 SPM 製品を直接リンクし、起動時の `S2JMaintenanceStore` dyld / Team ID エラーを回避 (`project.yml`)。
* **App Group:** `MaintenanceStorePaths.activeBackend` / `appGroupContainerURL`。署名済みビルドに `group.com.s2j.maintenance` を反映 (`project.yml` / `CozyBrewApp.entitlements`)。手順は `docs/apple-developer-app-group-setup.md`
* **品質:** `lint:swift` に `lint:maintenance-app-group` (entitlements 正本チェック)。ローカル用 `verify:maintenance-app-group` (署名・コンテナ確認、`scripts/verify-maintenance-app-group.sh`)
* **コード:** `Sources/`、`CozyBrewApp/` のクラス / 関数 / public 定義に日本語ドキュメントコメント (SwiftLint `docComments` 準拠)
* **開発:** `package.json` **1.1.1** (build: 6)
* **ローカライズ:** macOS 優先言語に追従 (`CFBundleLocalizations`、`CozyBrewL10n` の locale 解決)
* **docs:** `security_spec` / `SPEC` / `status` / `dependency_updates` / `overview` / `README` を上記に同期

## 1.1.0 - 2026-11-29

* SPM pin: `s2j-about-window` → `c923dfc`、`s2j-source-list` → `83dcf0` (`main`)
* **開発**: `package.json` 1.1.0 (build: 5)
* **Security (#22)**: サイドバー **Security** タブ — `brew vulns --json` / `BrewVulnsParser` / `BrewSecurityView`、Refresh は vulns 専用 (`refreshSecuritySnapshot`)
* **Security**: Homebrew v7の `patched` (CVE ID 列または vulnerability オブジェクト列) に対応。stdout から JSON 抽出、非ゼロ終了でも有効 JSON は表示
* **Security UX**: サイドバーバッジ — 赤 + 件数 (オープン CVE あり formula)、緑 + `0` (直近 Refresh 成功かつ0件のみ)、VoiceOver ラベル (en/ja)
* **Maintenance Store (#21)**: SPM **`S2JMaintenanceStore`**、`MaintenanceSnapshotMerger` (`@_spi(S2JFriend)`)、`slices.brew` 三軸 merge、`user-state.json` / 確認済み (Security ツールバー)
* **App**: App Group `group.com.s2j.maintenance`、Custom URL `s2j-cozy-brew://open/security`
* **開発**: `BrewManager+MaintenanceAndSecurity` 分割 (SwiftLint 行数)、回帰フィクスチャ `brew-vulns-*.json`
* **docs**: `brew-vulns-spec.md` / `maintenance-sharing-spec.md`、`status.md` `#21`/`#22` P0– P5追跡

## 1.0.27 - 2026-11-27

* SPM pin: `s2j-about-window` → `c923dfc`、`s2j-source-list` → `83dcf0` (`main`)
* **UX**: サイドバー件数バッジ — Installed / Outdated / Taps / Formulae / Casks (`BrewManager.sidebarBadgeCounts` → `badge`)。Warnings はカスタム表示のまま
* **ビルド**: `project.yml` を XcodeGen ProjectSpec 向けに整理 (`attributes.LastUpgradeCheck`、`sources` + `buildPhase: resources`、埋め込み framework の `settings.base`)。`xcodegen generate` の Unknown key 警告を解消
* **Acknowledgements**: `@s2j/acknowledgements` ^0.1.18 (ホスト行 License を `package.json` → SPDX に反映)。`patch-ack-host-license.mjs` 削除、`ACKNOWLEDGEMENTS.md` 再生成
* **docs**: `dependency_updates.md` に XcodeGen / リソース登録の注意を追記
* **開発**: `package.json` 1.0.27 (build: 4)、`@s2j/docs-linter` 1.0.38

## 1.0.26 - 2026-11-24

* SPM pin: `s2j-about-window` → `8aa296d` (3.0.14)、`s2j-source-list` → `a9f8cfd` (2.0.26、`main`)
* **Acknowledgements**: `ack:generate` で `ACKNOWLEDGEMENTS.md` を依存バージョンに合わせて更新

## 1.0.25 - 2026-11-24

* SPM pin: 変更なし (`s2j-source-list` `03edfcd`、`s2j-about-window` `41a2a76`、`main` 最新)
* **開発**: `install-applications.sh` に `--clean` (`build/DerivedData` 削除後 Release)。`npm run build:release:clean` / `install:applications:build:clean`
* **docs**: `dependency_updates.md`、`README.md` にクリーン付き install スクリプトを追記

## 1.0.24 - 2026-11-24

* SPM pin: `s2j-about-window` → `41a2a76` (3.0.12、`AboutHeaderOptions` / Issue #18)、`s2j-source-list` → `03edfcd` (`main`)
* **README**: Features 〜依存モジュール更新を現行実装に同期
* **UX**: About を S2J ヘッダー強化に合わせて更新 — `classicHorizontal`、ビルド番号 (`showBuildNumber`)、下段 **`GitHub Repository`** (`primaryLink`)。本文は短い説明のみ (`CozyBrewAbout`)
* **UX**: About ウィンドウを `minWidth` 480 / `defaultSize` 480×520に調整
* **ビルド**: 埋め込み framework の署名、`GENERATE_INFOPLIST_FILE` を `settingGroups.embeddedFramework` に集約 (Release の `bundle format unrecognized` / CodeSign 対策)
* **docs**: `SPEC.md` (About §4.3.2)、`dependency_updates.md` (署名、xcodegen、CodeSign トラブルシュート)

## 1.0.23 - 2026-11-23

* SPM pin: 変更なし (`s2j-source-list` `9e872f0`、`s2j-about-window` `01d4fae`、`main` 最新)
* **開発**: Release ビルドを `/Applications/CozyBrew.app` に `ditto` する `scripts/install-applications.sh` (`npm run install:applications` / `install:applications:build`、`build:release`)
* **ビルド**: `project.yml` の `DEVELOPMENT_TEAM` を Project 共通に統一 (空のターゲット Team 削除。Configuration 切替で Team が None に戻る問題の緩和)
* **docs**: `dependency_updates.md` に install スクリプト・署名注意を追記

## 1.0.22 - 2026-11-23

* SPM pin: `s2j-source-list` `9e872f0`、`s2j-about-window` `01d4fae` (`main` 最新)
* **README**: Features 〜依存モジュール更新を現行実装に同期
* **Settings (G6)**: **Settings…** (⌘,) — `CozyBrewSettingsView` (バージョン情報、Homebrew 環境ショートカット、Cakebrew 再取り込み、テレメトリ opt-in は `UserDefaults` 保存のみ・未送信)
* **UI (G7)**: **Homebrew 環境…** (⇧⌘ E) — `BrewEnvironmentView` で `brew config`、主要パス、CozyBrew データを read-only (コピー / Finder / ターミナル、`MainWindowView` の **Warnings** に遷移)
* **UX**: About を S2J `AboutView` の SwiftUI `Window(id: about-cozy-brew)` に統一 (初回中央)。`CozyBrewAboutPresenter` 削除
* **App**: `Settings { }`、`Window(id: homebrew-environment)`、メニュー ⇧⌘ E。`CozyBrewApp` の `.commands` を `WindowGroup` に付与 (SwiftFormat)
* **Service**: `BrewEnvironmentInfo` (`BrewEnvironmentFetcher` / `BrewEnvironmentSnapshot`)、`CozyBrewAppSettings`、`BrewManager.fetchEnvironmentSnapshot`、操作履歴・キャッシュのパス API
* **L10n**: Settings / Homebrew 環境の `CozyBrewL10n` + en/ja `Localizable.strings`
* **テスト**: `BrewEnvironmentFetcherTests`、`CozyBrewAppSettingsTests`
* **docs**: 設定二系統 (A/B)、G5– G7、`brew_integration_spec` §11、`architecture` / `SPEC` / `ux_flows_spec` / `overview` / `status` / `testing_spec` を同期

## 1.0.21 - 2026-11-22

* SPM pin: 変更なし (`s2j-source-list` `1f7375e`、`s2j-about-window` `290fbff`、`main` 最新)
* **UI**: パッケージ詳細に Installed Kegs、Options、Analytics、Recursive Runtime を表示 (`brew info --json=v2` + プレーン `brew info` → `BrewInfoTextParser` / `PackageInfoExtras`)
* **UX**: 詳細表示中は検索バーを非表示。一覧検索は入力即時フィルター (#17)
* **UX**: About を SwiftUI シートから S2J **`AboutWindow`** (`CozyBrewAboutPresenter`、タイトルバーで移動) に変更 (#9)。License / Acknowledgements は従来どおりバンドル表示 (#14相当)
* **Taps**: `refreshApplicationState()` で Tap 一覧も再取得。untap 確認に `brew tap-info --json` 要約 (#11)
* **Service**: `BrewManager+PackageInfo`、`BrewTapInfo` / `tapRemovalSummary`、`FormulaDecoding`
* **品質**: `BrewManager` / `Models` の行数制限に合わせた分割、`lint:swift` (SwiftLint / SwiftFormat) 通過
* **テスト**: `BrewInfoTextParserTests`、`BrewTapInfoTests`
* **docs**: `overview` / `architecture` / `status` / `testing_spec` / `brew_integration_spec` / `ux_flows_spec` / `SPEC.md` を上記に同期

## 1.0.20 - 2026-11-22

* **fix**: Taps の untap 確認を `confirmationDialog(isPresented:)` に変更 (SPM、CI `test-macos`、Periphery で `item:` が解決できない問題)
* **品質**: `BrewOperationHistory` / `BrewGitHubReadmeFetcher` の未使用 `var` 警告を解消
* **docs**: `testing_spec` / `ux_flows_spec` に SPM 向け SwiftUI 注意を追記

## 1.0.19 - 2026-11-22

* SPM pin: `s2j-source-list` → `1f7375e`、`s2j-about-window` → `290fbff` (`main`)
* **リファクタ**: Tap / Cakebrew / 履歴記録を `BrewManager+TapAndMigration.swift` に分割 (`replaceOperationHistory`)
* **品質**: `lint:swift` 通過 — `type_body_length`、行長、`optional_data_string_conversion`、`repeatedGuard` (`BrewGitHubReadmeFetcher`)
* **docs**: `architecture.md` に `BrewManager+TapAndMigration` を追記

* **Service**: `BrewOperationHistoryStore`、tap/untap (`addTap` / `removeTap`)、`CakebrewMigration`、`BrewGitHubReadmeFetcher` (`Package.infoMarkdown`)
* **UI**: `ProductShouldViews` (History、Cakebrew シート)、サイドバー History、詳細 README セクション
* **テスト**: `BrewOperationHistoryTests`、`BrewGitHubReadmeFetcherTests`、`CozyBrewUITests` `@MainActor` (Swift v6)
* **docs**: `status.md` プロダクトゴール (Should) 100%、`ux_flows_spec` / `brew_integration_spec` / `architecture` / `testing_spec` 同期

## 1.0.18 - 2026-11-22

* **UI**: サイドバー フェーズ2、`InstallFlowView`、`Upgrade All`、**Taps** (add/untap)、**History**、詳細 **README**、**Cakebrew** 移行シート
* **L10n/A11y**: `CozyBrewL10n` + en/ja `Localizable.strings`、主要画面の `accessibilityLabel`
* **テスト**: [docs/testing_spec.md](docs/testing_spec.md)、`BrewServiceIntegrationTests`、`CozyBrewUIComponentsTests` (`UISnapshotRenderTests`)、`CozyBrewUITests` (XCUITest、ローカル)
* **ビルド**: `Package.swift` / `project.yml` — UI リソース、`CozyBrewUIComponentsTests`、`knownLocalizations` en/ja
* **docs**: `status.md` 各セクション100%追跡、`SPEC.md` / `overview` / `ux_flows` / `architecture` / `security_spec` / `specs.md` 同期

## 1.0.17 - 2026-11-21

* CI `lint-swift`: Periphery を GitHub Release `3.8.0` + `DYLD_LIBRARY_PATH` (Xcode `libIndexStore.dylib`) で導入。Homebrew formula は upstream アーカイブにより deprecated 注釈が出るため

## 1.0.16 - 2026-11-21

* CI `lint-swift`: Periphery を `brew install periphery` (core formula、bottled) で導入。cask / GitHub Release 直置きは `libIndexStore.dylib` 未解決で `periphery version` が abort するため

## 1.0.15 - 2026-11-21

* GitHub Actions `swift-quality.yml` (`version:check` on Ubuntu、`lint:swift` on macOS)
* `docs/status.md` の **CI、ローカル品質** を100% に更新、`docs/SPEC.md` の CI/CD 記述を同期
* `package.json` を v1.0.15 (build: 4) に更新

## 1.0.14 - 2026-11-21

* `package.json` を v1.0.14 (build: 4) に更新
* SPM pin 更新 (`s2j-source-list` revision `0002d648` / `main`、`s2j-about-window` revision `f885a3bf` / `main`)
* ローカル Xcode 向け `CozyBrew.xcodeproj` / `CozyBrewApp` スキームメタデータの同期 (`LastUpgradeVersion` 等)
* npm devDependencies 更新 (`@s2j/acknowledgements` ^0.1.17、`@s2j/docs-linter` ^1.0.34)
* `ACKNOWLEDGEMENTS.md` を再生成 (2026-11-21)

## 1.0.13 - 2026-11-20

* Upgrade 失敗 UI を一覧先頭から **対象行の直下** に移動 (`PackageUpgradeFailurePanel` + `BrewUpgradeTerminalFallbackView`、詳細も同パネル)
* ツールバー **Refresh** を `refreshApplicationState()` に変更 (`brew update` → インストール済み、Outdated、services 再取得、`isLoading` でスピナー)。ターミナルで Cask を上げた後の Outdated 反映向け
* `refreshInstalledPackages` / `refreshOutdatedPackages` に `managingLoading` を追加 (一括 Refresh 時の二重トグル防止)
* Refresh 後に失敗行が Outdated から消えた場合、行下の失敗パネルを自動クリア
* 仕様同期: `brew_integration_spec` §5.3–5.4、`ux_flows_spec` §3.0/§4、`SPEC.md`、`architecture.md`、`overview.md`、`models_spec.md`、`security_spec.md`、`status.md`

* Cask Upgrade が `sudo` / TTY 不足等で GUI 内完了できないとき、一覧・詳細に **Continue in Terminal** を表示 (`MainWindowView` / `PackageDetailView`)
* **Copy Command** / **Run in Terminal** (`BrewUpgradeTerminalFallbackView`、`BrewTerminalLauncher`)。`BrewBinaryLocator` と同じ絶対パスで `brew upgrade --yes --cask` (先頭に `sudo brew` は付けない)
* 失敗ログのヒューリスティクスとコマンド組み立て (`BrewCaskTerminalFallback`)、失敗意訳の更新 (`BrewUserMessage`)
* Terminal 制御用 `NSAppleEventsUsageDescription` を `Info.plist` / `project.yml` に追加
* 仕様・状態: `brew_integration_spec` §5.3、`security_spec` §7、`ux_flows_spec` §2.4、`status.md`
* `BrewCaskTerminalFallbackTests` を追加

## 1.0.12 - 2026-11-16

* メインウィンドウのサイドバーを `S2JSourceList` + `S2JSourceListAdapter` に統合 (`s2j-source-list` v2.0.14以降を前提)
* アプリケーションのバージョンを `package.json` の `version` / `buildNumber` から同期 (`MARKETING_VERSION` / `CURRENT_PROJECT_VERSION`、`scripts/sync-app-version.mjs`、`npm run version:sync` / `version:check` / `version:bump-build`)
* リリース向け npm マイルストーン (`release:after-spm-update` 等、`scripts/release-milestones.sh`) と SPM pin 差分表示 (`npm run swift:pin-diff`)
* `package.json` を v1.0.12 (build: 4) に更新、`project.yml` / `Info.plist` を `$(MARKETING_VERSION)` 参照に変更
* `docs/status.md` を追加 (実装スナップショットの入口)。`docs/*` を現行実装に合わせて更新 (`InstallFlowView` 未配線、`overview` のゴール vs 実装表、完了率の再計算等)
* SPM 依存の pin 更新 (`s2j-source-list` revision `02e3ec4` / `main`、`s2j-about-window` revision `b6a31e1` / `main`。サイドバーは v2.0.14以降を前提)
* 仕様ドキュメント向け見出しタグ付与 (`scripts/apply-heading-tags.py`、`npm run docs:heading-tags`)
* `.textlintrc.json` を `@s2j/docs-linter` base preset + `preset-wp-docs-ja` に更新

## 1.0.11 - 2026-11-13

* デプロイターゲットを **macOS v15.0** に引き上げ (`Package.swift`、`project.yml`、`Info.plist`)
* `s2j-about-window` を **`main` 追従** (v3 / Textual。`s2j-source-list` と同様、`Package.resolved` で revision 固定)
* About で `LICENSE.txt` と `ACKNOWLEDGEMENTS.md` をバンドル同梱し、`licenseResourceName` / `acknowledgementsResourceName` でシート表示
* OSS Notice 生成: `@s2j/acknowledgements` (`ack:doctor` / `ack:generate`)、`ack.config.json` / `onot.yaml`、出力先 `CozyBrewApp/Resources/ACKNOWLEDGEMENTS.md`
* Python v3.13用 `.python-version`、ローカル `venv/` と `build/oss-notice/` を `.gitignore` に追加
* `README.md` の要件表記を macOS v15.0+ に更新
* `docs/SPEC.md`、`docs/overview.md`、`docs/architecture.md` を v15 / About v3 / Acknowledgements 前提に更新
* `docs/dependency_updates.md` に Xcode (`project.yml` → `xcodegen`) と `Package.swift` の SPM 二重管理の手順を追記
* SPM 依存を更新 (`s2j-about-window` → `dafc738` / `main`、`Package.resolved` 同期)

## 1.0.10 - 2026-11-08

* `Package.swift` の最小 macOS を v14.6に上げ、SPM 依存 (S2JSourceList / S2JAboutWindow) との整合を修正
* `lint-docs` ワークフローを Node.js v24・`actions/setup-node@v5`・`ubuntu-24.04` に更新

* SPM 依存を更新 (`s2j-about-window` → `97d4d26` / v2.0.12、`s2j-source-list` → `b700ea4` / v2.0.10)
* About ウィンドウを `S2JAboutWindow.AboutView` に統合し、プレースホルダー `AboutWindowView` を削除 (`CozyBrewAbout.swift`)
* アプリケーションアイコンを `Assets.xcassets` に追加 (Dock 表示用)
* Formulae / Casks サイドバーで未インストールパッケージのカタログ表示を追加 (`formulae.brew.sh` API、`BrewFormulaeAPIClient`、カタログ用モデル・パース)
* カタログ一覧の `A–E` 等ページ切替と検索、読み込み・エラー表示を `MainWindowView` に実装
* カタログ取得時のクラッシュ対策 (`Info.plist` の `CFBundleVersion` を文字列化、明示的 `User-Agent`)
* Swift 向け lint / ビルド用 npm スクリプトをエクステンション (`lint:swiftlint`、`lint:swiftformat`、`lint:periphery`、`lint:build` 等) と設定ファイル (`.swiftlint.yml`、`.periphery.yml`、`.swift-version`)
* Xcode ビルド・解析スキームを `CozyBrewApp` に統一
* カタログ、API パース、モデル周りのユニットテストを追加・更新
* 仕様ドキュメント (`docs/*`) をカタログ UI、Homebrew 連携の実装に合わせて更新
* バージョンを v1.0.10に更新 (`package.json`)

## 1.0.9 - 2026-11-06

* GitHub Actions を Node.js v24対応に更新 (`actions/checkout@v5`、`codecov/codecov-action@v7`、`actions/upload-artifact@v6`)
* `docs-lint` ワークフローの Node.js を v24に更新
* CI 仕様を `docs/SPEC.md` / `overview.md` に反映
* バージョンを v1.0.9に更新 (`package.json`)

## 1.0.8 - 2026-11-06

* SPM 依存を更新 (`s2j-about-window` → `94a9690` / v2.0.10、`s2j-source-list` → `696ecd5` / v2.0.8)
* `scripts/swift-deps.sh` を追加 (`swift:ncu` / `swift:ncu:update` / `swift:install` — npm の `ncu` 相当フロー)
* `docs/dependency_updates.md` を追加し、README / 各仕様から依存更新の手順を参照
* `package.json` に `overrides` を追加 (`glob`、`minimatch`)
* バージョンを v1.0.8に更新 (`package.json`)

## 1.0.7 - 2026-11-06

* `MainWindowView` の `#available` 分岐を削除し、`NavigationSplitView` のみに統一 (`ViewBuilder` の availability 警告を解消)
* `@s2j/docs-linter` を v1.0.32に更新
* バージョンを v1.0.7に更新 (`package.json`)

## 1.0.6 - 2026-10-02

* `@s2j/docs-linter` を v1.0.26に更新
* `.gitignore` に `*.code-workspace` を追加 (ローカル workspace を除外)
* 非推奨の `npm.enableScriptExplorer` を削除 (`.vscode/settings.json`)
* バージョンを v1.0.6に更新 (`package.json`)

## 1.0.5 - 2026-08-31

* `@s2j/docs-linter` を v1.0.23に更新
* SPM 依存を更新 (`s2j-about-window` → `721db87` / v2.0.6、`s2j-source-list` → `8036167` / v2.0.4)
* バージョンを v1.0.5に更新 (`package.json`)

## 1.0.4 - 2026-08-10

* `@s2j/docs-linter` を v1.0.22に更新
* `package.json` に `allowScripts` を追加 (`@s2j/docs-linter` のスクリプト実行を許可)
* バージョンを v1.0.4に更新 (`package.json`)

## 1.0.3 - 2026-07-23

* `@s2j/docs-linter` を v1.0.21に更新
* `.npmrc` を追加 (`legacy-peer-deps=true`、`allow-git=all` — npm v12+ で transitive GitHub 依存を許可)

## 1.0.2 - 2026-06-11

* `project.yml` に `projectFormat: xcode16_3` を追加し、`CozyBrew.xcodeproj` を Xcode v26.3形式 (`objectVersion` 90) に更新
* バージョンを v1.0.2に更新 (`package.json`、`project.yml`、About 画面を含む)
* `README.md` の macOS バッジを v14.0+に修正

## 1.0.1 - 2026-06-11

* Swift v6.3.x および Xcode v26.x に対応
* `CozyBrew.xcodeproj` を Xcode v26.3形式 (`objectVersion` 77) に更新し、推奨ビルド設定を適用
* `swift-tools-version` を v6.0に更新
* `BrewInstaller` のリアルタイム出力処理を Swift v6の並行性チェックに対応
* Xcode プロジェクトを SPM ローカル参照からネイティブ framework ターゲット構成に変更 (パッケージ二重読み込み、リンクエラーを解消)
* framework ターゲットに `GENERATE_INFOPLIST_FILE` を追加 (CodeSign 警告を解消)
* デプロイターゲットを macOS v14.6に統一 (`Info.plist` の `LSMinimumSystemVersion` を含む)
* `Cask` の `name` デコードを配列、文字列の両形式に対応
* `ModelsTests.testCaskDecoding` をデコード検証に修正
* `README.md` に macOS、Xcode バッジを追加
