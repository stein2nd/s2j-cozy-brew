# S2J CozyBrew — 依存モジュールの更新

本リポジトリでは、用途の異なる2系統の依存を管理します。

| 種別 | 定義ファイル | ロックファイル | 取得先 (npm の `node_modules` 相当) |
| --- | --- | --- | --- |
| ドキュメント lint (npm) | `package.json` | `package-lock.json` | `node_modules/` |
| Swift ライブラリ (SPM) | `Package.swift` | `Package.resolved` | `.build/` (通常は Git 管理外) |

Xcode プロジェクト利用時は、ルートの `Package.resolved` に加え、下記もそろえます。

* `s2j-cozy-brew.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`

### CozyBrew の開発用 npm スクリプト (抜粋) `{@dependency_updates:s-cozybrew-npm}`

| スクリプト | 用途 |
| --- | --- |
| `npm run xcode:generate` | `project.yml` から `s2j-cozy-brew.xcodeproj` を再生成 (`Sources/` に `.swift` を追加したあと必須) |
| `npm run lint:swift` | `xcode:generate` → `lint:maintenance-app-group` → SwiftLint → SwiftFormat → Periphery |
| `npm run lint:maintenance-app-group` | App Group 正本チェック (`verify-maintenance-app-group.sh --sources-only`、`CozyBrewApp.entitlements` + `project.yml`) |
| `npm run verify:maintenance-app-group` | ローカル: 署名済み `.app` の entitlements と Group コンテナ ([apple-developer-app-group-setup.md](apple-developer-app-group-setup.md)) |
| `npm run lint:periphery` | `periphery scan --strict` (`.periphery.yml`)。PATH 上の `periphery` バイナリが必要 |
| `npm run test:local:macOS` | `swift test` 等 ([testing_spec.md](testing_spec.md) の層どおり) |
| `npm run swift:install` | SPM の入れ直し (`Package.resolved` 更新 + Xcode 側にコピー)。**lint のたびには実行しない** |
| `npm run version:sync` | `package.json` の `version` / `buildNumber` → `project.yml`・`Info.plist` → `xcodegen` (アプリケーションの Version / Build の正本) |
| `npm run version:check` | 上記が同期済みか確認 (CI 向け) |
| `npm run version:bump-build` | `buildNumber` を +1してから `version:sync` 相当 |
| `npm run swift:pin-diff` | `Package.resolved` の Git 差分と identity 単位の要約 |
| `npm run release:after-spm-update` | SPM 更新後: `swift:ncu` → `xcode:generate` → `lint:build` |
| `npm run release:before-release-build` | Xcode **Release Build** の直前 |
| `npm run release:after-release-build` | Release ビルド後: `ack:doctor` → `ack:generate` |
| `npm run release:build-distribution` | 配布一式: `build:release` → `ack:doctor` → `ack:generate` |
| `npm run release:before-tag-push` | `git tag` / GitHub Release の直前 |
| `npm run release:package-zip` | `build/DerivedData` の Release `.app` を `S2J-Cozy-Brew-<version>-macOS.zip` に zip 化 |
| `npm run release:upload-github-asset` | 上記 zip を **同バージョン**の GitHub Release に添付 (`gh release upload`) |
| `npm run build:release` | Release を `build/DerivedData` にビルドのみ |
| `npm run build:release:clean` | 上記の前に `build/DerivedData` を削除 (フル Release。Finder の日付を新しくしたいとき) |
| `npm run install:applications` | Release `.app` を `/Applications/S2J Cozy Brew.app` に ditto (実行中は中止、`--build` でビルド併用) |
| `npm run install:applications:build` | 上記と同じ (Release ビルド → 複製) |
| `npm run install:applications:build:clean` | クリーン後に Release ビルド → `/Applications` に複製 (`--build --clean`) |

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
5. **Ack 用 Syft (fork):** [anchore/syft](https://github.com/anchore/syft) 本体に [stein2nd/syft `s2j/notice-filesystem-enrichment`](https://github.com/stein2nd/syft/tree/s2j/notice-filesystem-enrichment) がマージされるまで、**`ack:doctor` / `ack:generate` は fork ビルド必須**です。[`ack.config.json`](../ack.config.json) の `tools.syftPath` (開発機では隣接 clone の `../syft/bin/syft`) と `syft.extraArgs` (Notice filesystem enrichment) が有効なバイナリを指していることを、配布ビルドの直前に確認してください。ビルド手順は [ack-sbom-license-trace.md § Fork Syft](ack-sbom-license-trace.md#fork-syft-notice-enrichment-cozy-ack-traces-fork-syft) (`docs_mod` の `npm run build:go`)。
6. 配布ビルド: **`npm run release:before-release-build`** のあと **`npm run release:build-distribution`** (または `build:release` → **`npm run release:after-release-build`**)
7. `ACKNOWLEDGEMENTS.md` が変わったらコミットに含める → Run でスモーク
8. 公開前: CHANGELOG 追記 → commit → **`npm run release:before-tag-push`** → `git push` → `git tag v*` → `git push origin v*` → **`gh release create v*`** (本文は CHANGELOG)
9. **`npm run release:upload-github-asset`** — 手順6の Release `.app` を zip し、同じタグの GitHub Release に添付 (notarize は別途)

`npm run ack:generate` は Syft が Release `.app` の `CFBundleShortVersionString` を SBOM に載せるため、生成のあと **`scripts/sync-ack-host-from-package.mjs`** で Components 表のホスト行 Version を `package.json` の `version` に上書きします (`pipeline.noticeProductNameRef` / `noticeProductName` が製品名の正本)。**`npm run build:release*`** は `-derivedDataPath build/DerivedData` を使うため、[ack.config.json](../ack.config.json) の **`xcode.appPath`** を同じ配下の `CozyBrewApp.app` に固定しています (**`@s2j/acknowledgements` ^0.5.2** 以降、`appPath` から `build/DerivedData` 根を正しく推し `SourcePackages/checkouts` をスキャン)。未設定だと `~/Library/.../DerivedData` や **`.build/checkouts`** の古い checkout を読み、Version がずれます。`ack:generate` は **`CozyBrewApp/Resources/ACKNOWLEDGEMENTS.md` のみ** 更新するので、About で確認する前に **Release を再ビルド** するか、インストール済み `.app` を作り直してください。依存の `(unknown)` License を SPDX 上で追うときは **`npm run ack:generate:intermediate`** のあと [ack-sbom-license-trace.md](ack-sbom-license-trace.md) / **`npm run ack:trace-sbom`**、Syft/cataloger 検証は **`npm run ack:trace-sbom:partials`**、バージョン A/B は **`npm run ack:syft-ab-checkouts`**、`syft.extraArgs` 検証は **`npm run ack:syft-extraargs-experiments`**、上流 vs fork Notice の比較は **`npm run ack:compare-syft-variants`** ([ack-sbom-license-trace § A/B](ack-sbom-license-trace.md#上流-syft-vs-fork--ack-成果物-ab-2026-12-13-cozy-ack-traces-fork-syft-remeasure))、監査済み License は **`ack.package-overrides.json`** / `pipeline.packageOverrides` ([ack-sbom-license-trace § P8](ack-sbom-license-trace.md#p8-受け入れ-packageoverrides-cozy-ack-traces-package-overrides-p8)) ([ADR-008 ホスト手順](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/decisions/008-spm-sbom-license-and-copyright.md) / [s2j-acknowledgements 手順書](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/sbom-license-copyright-trace.md) 準拠)。

**CI と fork Syft:** [`.github/workflows/swift-quality.yml`](../.github/workflows/swift-quality.yml) と [`.github/workflows/swift-test.yml`](../.github/workflows/swift-test.yml) は **現状 `ack:doctor` / `ack:generate` を呼びません** (`lint:swift`・`swift test`・`version:check` のみ)。そのため **PR/Push の CI が `../syft/bin/syft` 欠如で落ちることはありません**。将来、Ack の再生成や `ACKNOWLEDGEMENTS.md` 整合を CI に載せる場合は、その **macOS job 内だけ** fork を checkout、ビルドし、`tools.syftPath` をワークスペース内のパス (例: `build/tools/syft`) に合わせるか、相当する overlay 設定が必要です。上流マージ後は Homebrew 等の Syft で `extraArgs` が通れば、fork 専用の CI 手順は外せます。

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
| **ローカル Mac** | `brew install periphery` (または PATH 上の3.x)。Xcode が入っていれば通常そのまま `npm run lint:swift` 可能 |
| **GitHub Actions** | `.github/workflows/swift-quality.yml` が正本。Release **3.8.0** zip + `DYLD_LIBRARY_PATH` (Xcode toolchain の `libIndexStore.dylib`)。Homebrew formula は deprecated 注釈が Actions に出るほか、過去に Release 直置きのみだと runner で IndexStore 未解決で abort したため CI では使わない |

workflow 内の `PERIPHERY_VERSION` を上げるときは、ローカルでも同じバージョンを試し、`lint:periphery` が通ることを確認してからコミットします。

### SPM の pin が変わったか見るには `{@dependency_updates:s-spm-pin}`

Xcode のオレンジ表示は **Git / 未保存** 向けで、「このサードパーティだけ古い」とは限りません。時間が経ってから差分をつかむには次が確実です。

| 手がかり | 内容 |
| --- | --- |
| **`npm run swift:ncu`** | リモートより pin が古い／`from:` より新 tag があると **終了コード1** と `↑ パッケージ名` 行 |
| **`npm run swift:pin-diff`** | コミット済み `Package.resolved` との diff と **identity ごとの before → after** |
| **Cursor / Git** | `Package.resolved` を開くと行単位の diff (npm の lock と同様) |

`swift:ncu` は **今この瞬間に更新可能か**、`pin-diff` は **いつ・どの identity が変わったか** の確認向けです。ack の前は **`swift:ncu` が通ること** をゲートにしてください。

### `S2JMaintenanceStore` (`s2j-maintenance-store`) `{@dependency_updates:s-s2jmaintenancestore-s2j-maintenance-store}`

Maintenance JSON / Merger SPI は **[s2j-maintenance-store](https://github.com/stein2nd/s2j-maintenance-store)** が正本です。CozyBrew は **`s2j-source-list` / `s2j-about-window` と同様 `branch: main` 追従** (`Package.swift` と `project.yml` を同一に保つ)。

| 項目 | 値 |
| --- | --- |
| URL | `https://github.com/stein2nd/s2j-maintenance-store.git` |
| 追従 | `main` (実 revision は `Package.resolved` を正とする) |

friend アプリケーション ([S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager)) も **同じ `main` 追従** にそろえ、App Group 上の merge 契約がずれないようにします。Store API 変更時は [s2j-maintenance-store CHANGELOG](https://github.com/stein2nd/s2j-maintenance-store/blob/main/CHANGELOG.md) を確認し、取り込み後は両アプリケーションでビルド・スモークします。Periphery / Merger ユニットテストの正本は Store リポの `lint:periphery` です。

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

## SPM (`s2j-maintenance-store` / `s2j-source-list` / `s2j-about-window`) `{@dependency_updates:s-spm-s2j-source-list-s2j-about-window}`

npm / Composer と同じ考え方を、`scripts/swift-deps.sh` と `package.json` のスクリプトで行います。

| 目的 | npm | SPM (本リポジトリ) |
| --- | --- | --- |
| 更新があるか確認 | `ncu` | `npm run swift:ncu` |
| 要件を最新にして入れ直し | `ncu -u` のあと `npm install` | `npm run swift:ncu:update` |
| ロックを捨て、入れ直し | `rm -rf node_modules package-lock.json && npm install` | `npm run swift:install` |

### 推奨フロー `{@dependency_updates:s-h010}`

```zsh
# 1. 更新があるか (更新ありなら終了コード 1)
npm run swift:ncu

# 2. 最新に更新して解決し直し
npm run swift:ncu:update

# 3. ビルドで確認
swift build
```

`swift:ncu:update` の内部では、おおむね下記を実行します。

* `Package.swift` で `from: "x.y.z"` 指定がある場合のみ、最新 tag に書き換え (`ncu -u` 相当)
* `swift package reset` → `Package.resolved` 削除 → `swift package update` (`npm install` 相当)
* Xcode 用 `Package.resolved` をルートと同期

### 現在の `Package.swift` (`branch: "main"`) `{@dependency_updates:s-package-swift-branch-main}`

`s2j-maintenance-store`・`s2j-source-list`・`s2j-about-window` は **`main` ブランチ追従** です。

* **`swift:ncu`:** `Package.resolved` の revision と GitHub の `main` 先頭を比較します。
* **`swift:ncu:update`:** `Package.swift` は変更不要 (`branch: main` のため)。続けて `swift:install` 相当で最新 `main` を取得します。

semver で pin したい場合は、`Package.swift` をたとえば `.package(url: "...", from: "2.0.0")` に変更すると、`swift:ncu:update` が最新 tag への `from` 更新も試みます。

### その他のコマンド `{@dependency_updates:s-h012}`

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

## 更新後 `{@dependency_updates:s-h014}`

* `swift build` または Xcode でビルド・テスト
* 変更した lock (`package-lock.json` / `Package.resolved` および Xcode 側) をコミット
* リリース時は `CHANGELOG.md` に追記

---

## 関連 `{@dependency_updates:s-h015}`

* [architecture.md](architecture.md) — モジュール構成と外部パッケージの位置付け
* [README.md](../README.md) — ビルド手順
