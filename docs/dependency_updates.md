# S2J CozyBrew — 依存モジュールの更新

本リポジトリでは、用途の異なる2系統の依存を管理します。

| 種別 | 定義ファイル | ロックファイル | 取得先 (npm の `node_modules` 相当) |
| --- | --- | --- | --- |
| ドキュメント lint (npm) | `package.json` | `package-lock.json` | `node_modules/` |
| Swift ライブラリ (SPM) | `Package.swift` | `Package.resolved` | `.build/` (通常は Git 管理外) |

Xcode プロジェクト利用時は、ルートの `Package.resolved` に加え、Xcode ワークスペース内の `swiftpm/Package.resolved` もそろえます。

* パス: `{project.yml の name}.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved` (本リポは `s2j-cozy-brew.xcodeproj/...`)
* `npm run swift:install` / `swift:ncu:update` が [`scripts/swift-deps.sh`](../scripts/swift-deps.sh) で自動同期 (`xcodegen` 未実行時はスキップ)

### CozyBrew の開発用 npm スクリプト (抜粋) `{@dependency_updates:s-cozybrew-npm}`

| スクリプト | 用途 |
| --- | --- |
| `npm run xcode:generate` | `project.yml` から `s2j-cozy-brew.xcodeproj` を再生成 (`Sources/` に `.swift` を追加したあと必須) |
| `npm run docs:heading-tags` | [`scripts/apply-heading-tags.py`](../scripts/apply-heading-tags.py) — `docs/**` と `docs_mod/**` の `.md` を走査し ATX 見出しに `{@<doc>:s…}` を付与 (ファイル一覧のハードコードなし) |
| `npm run lint:swift` | `xcode:generate` → `lint:maintenance-app-group` → SwiftLint → SwiftFormat → **`lint:build-index-for-periphery`** → `lint:periphery` |
| `npm run lint:maintenance-app-group` | App Group 正本チェック (`verify-maintenance-app-group.sh --sources-only`、`CozyBrewApp.entitlements` + `project.yml`) |
| `npm run verify:maintenance-app-group` | ローカル: 署名済み `.app` の entitlements と Group コンテナ ([apple-developer-app-group-setup.md](apple-developer-app-group-setup.md)) |
| `npm run lint:build-index-for-periphery` | [`scripts/build-index-for-periphery.sh`](../scripts/build-index-for-periphery.sh) — Index Store 付き `xcodebuild` (`.periphery.yml`) |
| `npm run lint:periphery` | [`scripts/lint-periphery.sh`](../scripts/lint-periphery.sh) → `periphery scan --strict` (Xcode toolchain 固定)。PATH 上の `periphery` バイナリが必要 |
| `npm run test:local:macOS` | `swift test` 等 ([testing_spec.md](testing_spec.md) の層どおり) |
| `npm run swift:install` | SPM の入れ直し (`Package.resolved` 更新 + Xcode 側にコピー)。**lint のたびには実行しない** |
| `npm run version:sync` | `package.json` の `version` / `buildNumber` → `project.yml`・`Info.plist` → `xcodegen`。併せて、**`package-lock.json` のルートバージョン** を `version` に追随 ([`sync-package-lock-version.mjs`](../scripts/sync-package-lock-version.mjs)。Syft / Acknowledgements 用。依存ツリーは触らない) |
| `npm run version:check` | 上記と **`package-lock.json` のルートバージョン** が同期済みか確認 (CI 向け。未同期なら exit **1**) |
| `npm run version:bump-build` | `buildNumber` を +1してから `version:sync` 相当 |
| `npm run swift:pin-diff` | [`scripts/spm-pin-diff.sh`](../scripts/spm-pin-diff.sh) — `Package.resolved` の Git 差分 (`project.yml` の `name:` から Xcode 側パスを解決) |
| `npm run release:after-spm-update` | [`release-milestones.sh`](../scripts/release-milestones.sh) — `swift:ncu` → `xcode:generate` → `lint:build` → `refresh-committed-xcodeproj` |
| `npm run release:before-release-build` | 同上 — `version:check` → `swift:ncu` |
| `npm run release:after-release-build` | 同上 — `ack:doctor` → `ack:generate` → `release:check-commit-paths` |
| `npm run release:build-distribution` | 同上 — `build:release` → Acknowledgements → `release:check-commit-paths` |
| `npm run release:refresh-xcodeproj` | `xcodebuild` 後に `project.yml` から `.xcodeproj` を再生成 ([`scripts/refresh-committed-xcodeproj.sh`](../scripts/refresh-committed-xcodeproj.sh)) |
| `npm run release:check-commit-paths` | リリース追跡パスの未コミット差分と `git add` 候補 ([`scripts/check-release-working-tree.sh`](../scripts/check-release-working-tree.sh) `--suggest`) |
| `npm run release:before-tag-push` | `git tag` / GitHub Release の直前 (`--require-clean` で追跡パスを検証) |
| `npm run release:package-zip` | `build/DerivedData` の Release `.app` を `S2J-Cozy-Brew-<version>-macOS.zip` に zip 化 |
| `npm run release:upload-github-asset` | 上記 zip を **同バージョン**の GitHub Release に添付 (`gh release upload`) |
| `npm run build:release` | Release を `build/DerivedData` にビルドのみ |
| `npm run build:release:clean` | 上記の前に `build/DerivedData` を削除 (フル Release。Finder の日付を新しくしたいとき) |
| `npm run install:applications` | Release `.app` を `/Applications/S2J Cozy Brew.app` に ditto (実行中は中止、`--build` でビルド併用) |
| `npm run install:applications:build` | 上記と同じ (Release ビルド → 複製) |
| `npm run install:applications:build:clean` | クリーン後に Release ビルド → `/Applications` に複製 (`--build --clean`) |
| `npm run ack:doctor` | Acknowledgements 前提 (fork Syft / 設定) の確認 |
| `npm run ack:generate` | [`link-spm-path-packages-for-ack.mjs`](../scripts/link-spm-path-packages-for-ack.mjs) → `s2j-acknowledgements generate` → [`sync-ack-host-from-package.mjs`](../scripts/sync-ack-host-from-package.mjs) |
| `npm run ack:generate:intermediate` | 上記 + Syft 中間 SBOM 保持 (`--keep-intermediate --verbose`) |
| `npm run ack:generate:skip-build` | 既存 Release `.app` / checkouts 前提で上記と同形 (初回または SPM 変更後は `build:release:clean` 推奨) |

### バージョン番号の正本 (CozyBrewApp) `{@dependency_updates:s-cozybrewapp}`

| 項目 | 正本 | 備考 |
| --- | --- | --- |
| 表示バージョン (`MARKETING_VERSION`) | `package.json` → `version` | SemVer。プレリリースは当面想定しない |
| ビルド (`CURRENT_PROJECT_VERSION`) | `package.json` → `buildNumber` | **配布物を出すたび** に更新 (同じ `version` の再配布は Build のみ +1) |
| Run Number | **使わない** | ローカル Release + `ack:generate` と整合させるため |

**リリースチェックリスト (配布用)**

1. 依存: 必要なら `ncu` 系 / `swift:ncu` → `swift:ncu:update` → `swift:install` → **`npm run release:after-spm-update`**
2. バージョン: `package.json` の `version` / `buildNumber` を更新 (Build のみなら **`npm run version:bump-build`**)
3. 同期: **`npm run version:sync`** (`bump-build` はここまで含む)
4. 品質: **`npm run lint:swift`** (日常どおり)
5. **Acknowledgements 用 Syft (fork):** [anchore/syft](https://github.com/anchore/syft) 本体に [stein2nd/syft `s2j/notice-filesystem-enrichment`](https://github.com/stein2nd/syft/tree/s2j/notice-filesystem-enrichment) がマージされるまで、**`ack:doctor` / `ack:generate` は fork ビルド必須**です。[`ack.config.json`](../ack.config.json) の `tools.syftPath` (開発機では隣接 clone の `../syft/bin/syft`) と `syft.extraArgs` (Notice filesystem enrichment) が有効なバイナリを指していることを、配布ビルドの直前に確認してください。ビルド手順は [ack-sbom-license-trace.md § Fork Syft](ack-sbom-license-trace.md#fork-syft-notice-enrichment-cozy-ack-traces-fork-syft) (`docs_mod` の `npm run build:go`)。
6. 配布ビルド: **`npm run release:before-release-build`** のあと **`npm run release:build-distribution`** (または `build:release` → **`npm run release:after-release-build`**)。`build:release*` / `install:applications* --build` は完了後に **`refresh-committed-xcodeproj`** を実行 (`release-commit-lib` 経由)
7. マイルストーン出力または **`npm run release:check-commit-paths`** で `.xcodeproj` / `ACKNOWLEDGEMENTS.md` / **`ACKNOWLEDGEMENTS.notice.json`** / `Package.resolved` 等をコミット → Run でスモーク
8. 公開前: CHANGELOG 追記 → **`npm run release:before-tag-push`** (`--require-clean`) → `git push` → `git tag v*` → `git push origin v*` → **`gh release create v*`** (本文は CHANGELOG)
9. **`npm run release:upload-github-asset`** — 手順6の Release `.app` を zip し、同じタグの GitHub Release に添付 (notarize は別途)

`npm run ack:generate` は Syft が Release `.app` の `CFBundleShortVersionString` を SBOM に載せるため、生成のあと **`scripts/sync-ack-host-from-package.mjs`** で Components 表のホスト行 Version を `package.json` の `version` に上書きします (`pipeline.noticeProductNameRef` / `noticeProductName` が製品名の正本)。**`npm run build:release*`** は `-derivedDataPath build/DerivedData` を使うため、[ack.config.json](../ack.config.json) の **`xcode.appPath`** を同じ配下の `CozyBrewApp.app` に固定しています (**`@s2j/acknowledgements` ^0.5.2** 以降、`appPath` から `build/DerivedData` 根を正しく推し `SourcePackages/checkouts` をスキャン)。未設定だと `~/Library/.../DerivedData` や **`.build/checkouts`** の古い checkout を読み、Version がずれます。`ack:generate` は **`CozyBrewApp/Resources/ACKNOWLEDGEMENTS.md`** と同ディレクトリの **`ACKNOWLEDGEMENTS.notice.json`** (**ADR-008** D4、oss-notice ボイラープレート) を更新します。謝辞 UI の **見出し・表ラベル等の表示言語** は `ack.config.json` の `pipeline.noticeLocale` ではなく [**s2j-about-window**](https://github.com/stein2nd/s2j-about-window) の `notice.*` キーで表示時 l10n します (v1.3.0で固定日本語 Markdown を生成していた `noticeLocale` は廃止)。[`release-commit-lib.sh`](../scripts/release-commit-lib.sh) が `.md` に対する `.notice.json` をリリース追跡パスに含めます。About で確認する前に **Release を再ビルド** するか、インストール済み `.app` を作り直してください。依存の `(unknown)` License を SPDX 上で追うときは **`npm run ack:generate:intermediate`** のあと [ack-sbom-license-trace.md](ack-sbom-license-trace.md) / **`npm run ack:trace-sbom`**、Syft/cataloger 検証は **`npm run ack:trace-sbom:partials`**、バージョン A/B は **`npm run ack:syft-ab-checkouts`**、`syft.extraArgs` 検証は **`npm run ack:syft-extraargs-experiments`**、上流 vs fork Notice の比較は **`npm run ack:compare-syft-variants`** ([ack-sbom-license-trace § A/B](ack-sbom-license-trace.md#上流-syft-vs-fork--ack-成果物-ab-2026-12-13-cozy-ack-traces-fork-syft-remeasure))、監査済み License は **`ack.package-overrides.json`** / `pipeline.packageOverrides` ([ack-sbom-license-trace § P8](ack-sbom-license-trace.md#p8-受け入れ-packageoverrides-cozy-ack-traces-package-overrides-p8)) ([ADR-008 ホスト手順](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/decisions/008-spm-sbom-license-and-copyright.md) / [s2j-acknowledgements 手順書](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/sbom-license-copyright-trace.md) 準拠)。

**ローカル monorepo 開発** (**ADR-010** 検証): 隣接 clone がある環境では `package.json` の `@s2j/acknowledgements` / `@s2j/oss-notice` を `file:../…` に差し替えてよい。**未 commit の `s2j-about-window` を試すときは `project.yml` / `Package.swift` で `path: ../s2j-about-window` を正本にしてよい** (実装確認用)。`path:` だけでは `SourcePackages/checkouts` に複製されないうえ、Syft の `checkouts` 一括スキャンは **symlink 先をたどらない**。`ack:generate` は先頭で [`link-spm-path-packages-for-ack.mjs`](../scripts/link-spm-path-packages-for-ack.mjs) が **rsync で実ディレクトリをミラー** し (`.build` / `build` / `node_modules` 等は除外)、未 commit の `package.json` / `LICENSE` を Components に載せる。**手順:** `npm run build:release:clean` のあと `npm run ack:generate` (リンクは `ack.config.json` の `xcode.appPath` から checkouts を解決)。**タグ付き Release / CI** では `url:` + `branch: main` に戻し、ミラースクリプトは `packages:` に `path:` がなければ何もしない。about-window だけ直したあとは **`ack:generate` のみ** で Components が追随 (checkouts は既存ビルドから生成済みであること)。

**CI と fork Syft:** [`.github/workflows/swift-quality.yml`](../.github/workflows/swift-quality.yml) と [`.github/workflows/swift-test.yml`](../.github/workflows/swift-test.yml) は **現状 `ack:doctor` / `ack:generate` を呼びません** (`lint:swift`・`swift test`・`version:check` のみ)。そのため **PR/Push の CI が `../syft/bin/syft` 欠如で落ちることはありません**。将来、Acknowledgements の再生成や `ACKNOWLEDGEMENTS.md` 整合を CI に載せる場合は、その **macOS job 内だけ** fork を checkout、ビルドし、`tools.syftPath` をワークスペース内のパス (例: `build/tools/syft`) に合わせるか、相当する overlay 設定が必要です。上流マージ後は Homebrew 等の Syft で `extraArgs` が通れば、fork 専用の CI 手順は外せます。

`lint:swift` のたびに `version:sync` は不要です。**配布・タグの直前** だけ上記マイルストーンを使います。

`CozyBrewUIComponents` の `Localizable.strings` を更新したあとは **`npm run xcode:generate`** で Xcode プロジェクトにリソースを反映してください。

**en → ja の追随:** 正本は `en.lproj/Localizable.strings`。キー追加・並び替え後は **`npm run l10n:sync-ja`** で `ja.lproj` を同期し、日本語訳を追記します。CI 向け確認は **`npm run l10n:check-ja`** (`scripts/sync-localizable-strings.py`)。

**表示言語 (en/ja):** macOS の **システム設定 → 一般 → 言語と地域 → 優先する言語** に従い、`CozyBrewL10n` が `CozyBrewUIComponents` 内の `Localizable.strings` を解決します。アプリケーションは `project.yml` の `CFBundleLocalizations` (`en` / `ja`) と `CFBundleAllowMixedLocalizations` で日本語をサポート宣言しています (開発言語・フォールバックは `en`)。詳細は [security_spec.md §4.1](security_spec.md#41-ローカライズ-security_specs4-1)。

### 署名 (Team / Configuration) `{@dependency_updates:s-team-configuration}`

* **正本:** `project.yml` の `settings.base` に `CODE_SIGN_STYLE: Automatic` と `DEVELOPMENT_TEAM` を置きます。`CozyBrewApp` ターゲットに **空の** `DEVELOPMENT_TEAM: ""` を書くと、Project の Configuration を Debug ↔ Release で切り替えたときに Xcode の **Signing** が None に見えることがあります (ターゲット側の空値が Project より優先されるため)。
* **`npm run xcode:generate` のあと:** Xcode を閉じてから再生成するか、プロジェクトを開き直してください。Team が別 ID なら `project.yml` の `DEVELOPMENT_TEAM` を自分の Team に変えてから `xcodegen` します。
* **Framework の Signing Certificate:** 埋め込み framework (Core / Service / UIComponents) は Xcode 推奨どおり **`Don't Code Sign`** (`CODE_SIGNING_ALLOWED: NO`、`CODE_SIGN_IDENTITY: "-"`)。**Signing UI が None / Don't Code Sign / Sign to Run Locally でも正常**です。実際の署名は `CozyBrew.app` への **Embed Frameworks (CodeSignOnCopy)** で行います。Team は Project 共通の `DEVELOPMENT_TEAM` を参照します。
* **`xcodegen generate` の Unknown key:** 正本は [XcodeGen ProjectSpec](https://github.com/yonaskolb/XcodeGen/blob/master/Docs/ProjectSpec.md) に合わせる。`LastUpgradeCheck` はルート `attributes`、`resources` は `sources` + `buildPhase: resources`、framework の `PRODUCT_*` は `settings.base`(`groups` と併用時)。`s2j-about-window` の `project.yml` も同型。
* **Release で `bundle format unrecognized` (CodeSign):** 埋め込み framework に **`Versions/A/Resources/Info.plist` がない** と失敗します。`settingGroups.embeddedFramework` に `GENERATE_INFOPLIST_FILE: YES` を含めること (XcodeGen で `groups` のみにしたとき plist 生成が落ちることがある)。修正後は **Clean Build Folder** または `rm -rf build/DerivedData` を推奨。
* **Run 時 `Library not loaded: @rpath/S2JMaintenanceStore_…PackageProduct` / Team ID 不一致:** 自前 framework (Core / Service / UI) **だけ** が SPM をリンクしていると、Package 製品がアプリケーションに埋め込まれず dyld が DerivedData 内を探して署名不一致になることがあります。`CozyBrewApp` ターゲットから **`S2JMaintenanceStore` / `S2JSourceList` / `S2JAboutWindow` を直接リンク** する (`project.yml` 参照)。Xcode が Package 埋め込みを担うため **`embed: true` は付けない** (二重コピーで `Unexpected duplicate tasks` になる)。変更後は **Product → Clean Build Folder** を推奨。
* **「Update to recommended settings」:** ダイアログの主な内容は次のとおり。**Perform Changes する前に** `project.yml` と重複しないか確認し、正本は `npm run xcode:generate` を推奨します。
  * **Disable Code Signing** (各 framework): 上記と同じ。`settingGroups.embeddedFramework` で吸収済み。
  * **モジュール Verifier の有効化**: `ENABLE_MODULE_VERIFIER: YES` と `MODULE_VERIFIER_SUPPORTED_LANGUAGE_STANDARDS: gnu11 gnu++14` (framework グループ)。
  * **Missing Localizability**: Project の `CLANG_ANALYZER_LOCALIZABILITY_NONLOCALIZED` (en/ja 向け)。
  * **Enable Register App Groups** (`CozyBrewApp`): `group.com.s2j.maintenance` 利用時は `REGISTER_APP_GROUPS: YES` を `CozyBrewApp` の `settings` に記載 (entitlements だけでは Xcode 推奨が残る)。`lint:maintenance-app-group` が `project.yml` / 生成済み `project.pbxproj` を検証します。
* **Project > Info > Configurations が Debug に戻る:** `options.defaultConfig: Release` を指定しないと `xcodegen` 後は **Debug が command-line デフォルト** になります。Release に直したあと上記 **Register App Groups** 等の推奨ダイアログが出やすいので、**Xcode で手変更せず** `project.yml` を直して `npm run xcode:generate` してください。

### Periphery (ローカル vs CI) `{@dependency_updates:s-periphery-vs-ci}`

| 環境 | 推奨 |
| --- | --- |
| **ローカル Mac** | `brew install periphery` (または PATH 上の v3.x)。**`lint:swift`** が **`lint:build-index-for-periphery`** で Index を生成したあと、**`lint:periphery`** は **`lint-periphery.sh`** のみ (swiftly の PATH 優先に左右されない) |
| **GitHub Actions** | `.github/workflows/swift-quality.yml` が正本。Release **3.8.0** zip + `DYLD_LIBRARY_PATH` (Xcode toolchain の `libIndexStore.dylib`)。Homebrew formula は deprecated 注釈が Actions に出るほか、過去に Release 直置きのみだと runner で IndexStore 未解決で abort したため CI では使わない |

**Swift / シェル:** コンパイラの正本は **Xcode** (`xcode-select` / `xcrun`)。SPM は `scripts/swift-deps.sh` が `env -u TOOLCHAINS xcrun swift` を使う。ローカルでは **ログインシェル (Cursor の `zsh -l` 含む) と対話シェルで同じ `which swift` になるよう** `.zprofile` から `.zshrc` を読み、Xcode toolchain を PATH 先頭にする。`~/.swiftly/env.sh` で swiftly を PATH 先頭にしていると、リポの `.swift-version` (`6.0`) と未インストール toolchain で **`swift -version` が失敗し Periphery が abort (終了 `133`)** することがある。swift.org 向けは `cd ~ && swiftly use …` でグローバルデフォルトを変え、**リポ内で `swiftly use` すると `.swift-version` を書き換える** ので注意すること。

workflow 内の `PERIPHERY_VERSION` を上げるときは、ローカルでも同じバージョンを試し、`lint:periphery` が通ることを確認してからコミットします。

[`.periphery.yml`](../.periphery.yml) (本リポ):

| キー | 用途 |
| --- | --- |
| `retain_swift_ui_previews: true` | SPM 依存 `s2j-about-window` の `#if DEBUG` `PreviewProvider` / `PreviewContent` を未使用扱いにしない (ホストスキームで `lint:periphery` するとき必須) |
| `retain_unused_imported_modules: [S2JAboutWindow]` | `CozyBrewAboutHostView` の `import S2JAboutWindow` — `AboutView` 利用でも Periphery が unused import と誤判定するため |
| `exclude_targets: S2JMaintenanceStore` | Cozy Brew は Store の merge API を参照しないため、依存ターゲット全体の偽陽性を除外 (正本 API、Periphery 正本は [s2j-maintenance-store](https://github.com/stein2nd/s2j-maintenance-store)) |

### リリース用補助スクリプト (xcodeproj / 追跡パス) `{@dependency_updates:s-xcodeproj}`

| スクリプト | 役割 |
| --- | --- |
| [`release-commit-lib.sh`](../scripts/release-commit-lib.sh) | `project.yml` の `name:` 読取、追跡パス組み立て (**S2J 共通**。各リポで同一内容を維持) |
| [`refresh-committed-xcodeproj.sh`](../scripts/refresh-committed-xcodeproj.sh) | `xcodebuild` 後に `npm run xcode:generate` で Git 追跡 `.xcodeproj` を正規化 |
| [`check-release-working-tree.sh`](../scripts/check-release-working-tree.sh) | refresh 後に未コミット差分を列挙 (`--suggest` / `--require-clean`) |
| [`release-milestones.sh`](../scripts/release-milestones.sh) | 上記を `release:*` マイルストーンに組込み (`ack.config` なしリポは、Acknowledgements をスキップ) |
| [`sync-app-version.mjs`](../scripts/sync-app-version.mjs) | macOS **アプリケーション** — `package.json` → `CozyBrewApp` の `project.yml` / `Info.plist` |
| [`sync-package-version.mjs`](../scripts/sync-package-version.mjs) | **SPM ライブラリ** — `package.json` `version` → 全ターゲットの `MARKETING_VERSION` (兄弟リポ向け。本リポは未使用) |
| [`package-release-zip.sh`](../scripts/package-release-zip.sh) / [`upload-github-release-asset.sh`](../scripts/upload-github-release-asset.sh) | Release `.app` の zip と GitHub Release 添付 (アプリケーション配布リポ専用) |

追跡対象の例 (本リポ): `{name}.xcodeproj` 配下、`project.yml`、`package.json`、`CHANGELOG.md`、`Package.resolved`、Xcode workspace 内 `Package.resolved`、`CozyBrewApp/Resources/ACKNOWLEDGEMENTS.md`、**`ACKNOWLEDGEMENTS.notice.json`**。`.swiftfpm` は Git 追跡時のみ (Package Dashboard 向け)。

### SPM の pin が変わったか見るには `{@dependency_updates:s-spm-pin}`

Xcode のオレンジ表示は **Git / 未保存** 向けで、「このサードパーティだけ古い」とは限りません。時間が経ってから差分をつかむには次が確実です。

| 手がかり | 内容 |
| --- | --- |
| **`npm run swift:ncu`** | リモートより pin が古い / `from:` より新 tag があると終了コード **1** と `↑ パッケージ名` 行 |
| **`npm run swift:pin-diff`** | コミット済み `Package.resolved` との diff と **identity ごとの before → after** |
| **Cursor / Git** | `Package.resolved` を開くと行単位の diff (npm の lock と同様) |

`swift:ncu` は **今この瞬間に更新可能か**、`pin-diff` は **いつ・どの identity が変わったか** の確認向けです。ack の前は **`swift:ncu` が通ること** をゲートにしてください。

### `S2JMaintenanceStore` (`s2j-maintenance-store`) `{@dependency_updates:s-s2jmaintenancestore-s2j-maintenance-store}`

Maintenance JSON / Merger SPI は **[s2j-maintenance-store](https://github.com/stein2nd/s2j-maintenance-store)** が正本です。CozyBrew は **`s2j-source-list` / `s2j-about-window` と同様 `branch: main` 追従** (`Package.swift` と `project.yml` を同一に保つ)。

| 項目 | 値 |
| --- | --- |
| URL | `https://github.com/stein2nd/s2j-maintenance-store.git` |
| 追従 | `main` (実 revision は `Package.resolved` を正とする) |

friend アプリケーション ([S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager)) も **同じ `main` 追従** にそろえ、App Group 上の merge 契約がずれないようにします。Store API 変更時は [s2j-maintenance-store CHANGELOG](https://github.com/stein2nd/s2j-maintenance-store/blob/main/CHANGELOG.md) とタグ (例: **`v0.0.5`**) を確認し、`swift package update s2j-maintenance-store` で `Package.resolved` を更新してコミットします。取り込み後は両アプリケーションでビルド・スモークします。Periphery / Merger ユニットテストの正本は Store リポの `lint:periphery` ([`scripts/lint-periphery.sh`](https://github.com/stein2nd/s2j-maintenance-store/blob/main/scripts/lint-periphery.sh)) です。Store タグ手順は [s2j-maintenance-store `SPEC_CICD.md` §6](https://github.com/stein2nd/s2j-maintenance-store/blob/main/docs/SPEC_CICD.md)、XcodeGen フォルト (`defaultConfig: Release`) は同 **§5** を参照してください。

### `s2j-source-list` の最低バージョン `{@dependency_updates:s-s2j-source-list}`

CozyBrew のサイドバーは **`s2j-source-list` v2.0.14以降** を前提とします (サイドバー選択時の SwiftUI 警告修正、`SidebarView` の二重タップ整理。[s2j-source-list#10](https://github.com/stein2nd/s2j-source-list/issues/10))。

`Package.resolved` の revision をコミットし、Xcode と CLI で同じ pin を使ってください。`main` 追従で更新するときは `npm run swift:ncu` / `swift:install` のあとビルド・手動スモーク (サイドバー選択) を行います。

---

## npm (`@s2j/docs-linter` など) `{@dependency_updates:s-npm-s2j-docs-linter}`

他 S2J リポジトリと同様、**確認 → 要件更新 → 入れ直し** の順で行います。

1. **更新があるか確認** (`ncu` 相当)

   ```zsh
   ncu
   ```

2. **`package.json` のバージョン範囲を最新に更新** (`ncu -u` 相当)

   ```zsh
   ncu -u
   ```

3. **その時点の最新で入れ直し** (`npm install` 相当)

   ```zsh
   rm -rf node_modules package-lock.json
   npm install
   ```

初回セットアップや lock のみ再生成する場合は、手順3のみ (`npm install`) でかまいません。

---

## SPM (`s2j-maintenance-store` / `s2j-source-list` / `s2j-about-window`) `{@dependency_updates:s-spm-s2j-maintenance-store-s2j-source-list-s2}`

npm / Composer と同じ考え方を、`scripts/swift-deps.sh` と `package.json` のスクリプトで行います。

| 目的 | npm | SPM (本リポジトリ) |
| --- | --- | --- |
| 更新があるか確認 | `ncu` | `npm run swift:ncu` |
| 要件を最新にして入れ直し | `ncu -u` のあと `npm install` | `npm run swift:ncu:update` |
| ロックを捨て、入れ直し | `rm -rf node_modules package-lock.json && npm install` | `npm run swift:install` |

### 推奨フロー `{@dependency_updates:s-h011}`

```zsh
# 1. 更新があるか (更新ありなら終了コード 1)
npm run swift:ncu

# 2. 最新に更新して解決し直し
npm run swift:ncu:update

# 3. ビルドで確認
swift build
```

`swift:ncu:update` の内部では、おおむね下記を実行します。

* `Package.swift` で `from: "x.y.z"` 指定がある場合のみ、最新 SemVer Git tag に書き換え (`ncu -u` 相当)。リモート tag が **`vX.Y.Z`** のとき manifest には **`v` なし** `X.Y.Z` を書く (S2J リポの tag 命名と `from:` 慣例)
* `swift package reset` → `Package.resolved` 削除 → `swift package update` (`npm install` 相当)
* ルートの `Package.resolved` を `project.yml` の `name` から解決した `{name}.xcodeproj/.../swiftpm/Package.resolved` に同期 (`.xcodeproj` 未生成時はスキップ)
* `swift package` は **`xcrun swift`** (`TOOLCHAINS` 未設定) で実行。swift.org 単体 toolchain と Xcode SDK の混在は manifest コンパイルエラーになりやすい
* `.build` 使用中は reset を **事前スキップ** (`lsof`)。reset 失敗時も **update のみ続行** (swift の stderr は `SWIFT_DEPS_VERBOSE=1` 時のみ)。完全入れ直しは `rm -rf .build` 後に `swift:install`

### `check` / `install` と `Package.resolved` 未生成 `{@dependency_updates:s-check-install-package-resolved}`

`Package.swift` に `.package(` 依存が **ない** リポ ([s2j-maintenance-store](https://github.com/stein2nd/s2j-maintenance-store) など) では、SPM は **`Package.resolved` を生成しません**。

| コマンド | 挙動 |
| --- | --- |
| `check` (`swift:ncu`) | 「`.package` 依存なし」と表示し終了コード **0** |
| `install` | 完了メッセージのみ (失敗扱いにしない) |

**本リポ (CozyBrew):** 外部 `.package` あり。初回 clone 後などで `Package.resolved` がないときは `npm run swift:install` でロックを生成し、以降は `swift:ncu` が pin 差分を報告します (更新候補時は終了コード **1**)。

### `path:` 依存と `Package.resolved` `{@dependency_updates:s-spm-path-package-resolved}`

SwiftPM は **リモート** 依存だけを `Package.resolved` の `pins[]` に書きます。**`.package(path: …)` は pin 対象外**で、`swift:install` 後も `s2j-about-window` 行は **出ません** (不具合ではありません)。解決先は常に `Package.swift` / `project.yml` の相対パス上のツリーです。

| 確認したいこと | 手段 |
| --- | --- |
| About Window がビルドに載っているか | Release / `lint:build` が通る、Xcode の Package Dependencies に local 表示 |
| 隣リポの版 (Acknowledgements Components) | 隣 clone の `package.json` `version` + `ack:generate` ([§ローカル monorepo](#cozybrew-の開発用-npm-スクリプト-抜粋-dependency-updatess-cozybrew-npm) の rsync ミラー) |
| リリース用 Git revision | **Release 前** に `url:` + `branch: main` に戻し、`swift:install` → `Package.resolved` に pin をコミット |

`npm run swift:ncu` は `path:` 依存について **`○ … (path 依存 — pins 対象外)`** と参考表示します (`branch: main` の revision 比較は行いません)。

### 現在の `Package.swift` (`branch: "main"`) `{@dependency_updates:s-package-swift-branch-main}`

`s2j-maintenance-store`・`s2j-source-list` は **`main` ブランチ追従** (`Package.resolved` に pin)。**ローカル開発**で `s2j-about-window` だけ `path:` にしているときは上節のとおり **pin に載りません** (配布時は `url:` + `branch: main` に戻す)。

* **`swift:ncu`:** `Package.resolved` の revision と GitHub の `main` 先頭を比較します。各行の **`latest tag`** は `git ls-remote --tags` から拾った **最新 SemVer Git タグ** (`v2.0.31` / `2.0.31` 両対応) の参考表示です (`✓` / `↑` のどちらでも表示)。GitHub Releases の Latest と一致させるには **リリースと同じ名前で Git tag** を付けます (`gh release create v2.0.31` 等)。**Release の `--title` だけ** では SPM スクリプトには反映されません。`main` 追従の更新先はあくまで **`main` の revision** (矢印の右) です。
* **`swift:ncu:update`:** `Package.swift` は変更不要 (`branch: main` のため)。続けて `swift:install` 相当で最新 `main` を取得します。

#### `swift:ncu` の表示例 (`branch: main`) `{@dependency_updates:s-swift-ncu-branch-main}`

```text
✓ s2j-maintenance-store: 45188a0 (main は最新)
  latest tag: v0.0.5
↑ s2j-source-list: fe314ca → 1c5d4a5 (main)
  latest tag: v2.0.31
✓ s2j-about-window: c7980e2 (main は最新)
  latest tag: v3.0.20
```

| 記号 | 意味 |
| --- | --- |
| `↑` … `abcdef1 → fedcba9 (main)` | `Package.resolved` の pin が **`main` 先端より古い** → 終了コード **1** |
| `✓` … `(main は最新)` | pin が **`main` 先端と一致** |
| `latest tag:` | **参考**。実際に `install` で取るのは **`main` の revision** (矢印の右)。Releases の Latest 表示とそろえるには **同名の Git tag** が必要 (`gh release create v2.0.31` 等。`--title` のみでは反映されない) |

実装は S2J 共通 [`scripts/swift-deps.sh`](../scripts/swift-deps.sh) (About Window / Source List / Maintenance Store / CLI Manager / Package Dashboard と横並び)。

semver で pin したい場合は、`Package.swift` をたとえば `.package(url: "...", from: "2.0.0")` に変更すると、`swift:ncu:update` が最新 tag への `from` 更新も試みます。

### その他のコマンド `{@dependency_updates:s-h015}`

```zsh
npm run swift:update      # swift package update のみ (クリーン入れ直しなし)
npm run swift:resolve     # 既存 lock を満たす範囲で解決
npm run swift:show-deps   # 依存ツリー表示
```

Xcode から更新する場合: `File → Packages → Update to Latest Package Versions`

### Xcode と `Package.swift` の二重管理 (重要) `{@dependency_updates:s-xcode-package-swift}`

CozyBrew では SPM 依存が **2経路** あります。

| 経路 | 定義 | ロック |
| --- | --- | --- |
| **CLI / `swift build`** | ルート `Package.swift` | ルート `Package.resolved` |
| **Xcode (`s2j-cozy-brew.xcodeproj`)** | `project.yml` の `packages:` → `xcodegen` が `project.pbxproj` に書く | `s2j-cozy-brew.xcodeproj/.../swiftpm/Package.resolved` |

`project.yml` で `branch: main` にしても、**`xcodegen generate` 前の `project.pbxproj` に `minimumVersion` が残っている** と、Xcode の **`Reset Package Caches`** 後に **semver (例: 3.0.1) 表示に戻ります**。

**`main` 追従にそろえたあと**

1. `project.yml` で `branch: main` を確認
2. `npm run xcode:generate` (`pbxproj` の `requirement` が `kind = branch` になること)
3. `npm run swift:install` (ルート `Package.resolved` を更新し、Xcode 側にコピー)

Xcode の Package Dependencies パネルでは、`main` 指定でも **近い tag 番号が併記される** ことがあります。正は **`Package.resolved` の `state.branch`** です。

---

## 更新後 `{@dependency_updates:s-h017}`

* `swift build` または Xcode でビルド・テスト
* 変更した lock (`package-lock.json` / `Package.resolved` および Xcode 側) をコミット
* リリース時は `CHANGELOG.md` に追記

---

## 関連 `{@dependency_updates:s-h018}`

* [architecture.md](architecture.md) — モジュール構成と外部パッケージの位置付け
* [README.md](../README.md) — ビルド手順
