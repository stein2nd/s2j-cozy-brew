# S2J CozyBrew — ポーティング個別仕様書 (Swift Package + App Target 方針)

> **仕様の細分化**: 本ドキュメントは包括版です。AI 伴走・メンテの観点では、[specs.md](specs.md) を起点に各 spec を参照する構成を推奨します。

## はじめに `{@spec:s-h001}`

* 本ドキュメントでは、Swift アプリケーション「S2J CozyBrew」の専用仕様を定義します。
* 本アプリケーションの設計は、下記の共通 SPEC に準拠します。
    * [Swift/SwiftUI 共通仕様](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC.md)
* 下記は、本アプリケーション固有の仕様をまとめたものです。

## 1. プロジェクト概要 `{@spec:s1}`

* **名称:** S2J CozyBrew
* **Swift Package 名:** s2j-cozy-brew
* **元リポジトリ:** [Cakebrew](https://github.com/brunophilipe/Cakebrew)
* **目的:** AppKit ベースの「Cakebrew」を SwiftUI / Swift を用いて再実装します。
  * コアロジックや再利用可能な部品は Swift Package 化します (s2j-cozy-brew 等)。
  * アプリケーション本体は Xcode App Target (CozyBrew.app) で管理します。
* **対応 OS:** macOS v15.0以上 (`Package.swift` / `project.yml` / `Info.plist` の `LSMinimumSystemVersion` で統一)
* 設計方針の核:
  * **再利用性 (Package) と実行可能アプリケーション (App Target) の分離** です。
  * UI 再利用部品や Brew 操作ロジックは Swift Package として設計・テスト可能にし、アプリケーション固有のバンドル資産、Info.plist、署名等は App Target に置きます。

S2J CozyBrew (Swift Package 名: `s2j-cozy-brew`) は、AppKit で実装された既存の **Cakebrew** を、**SwiftUI / Swift** ベースに再実装してモダナイズすることを目的とします。
ユーザー層は「ターミナル操作に慣れていない一般ユーザー (for the rest of us)」を想定し、Homebrew (以下 brew) をローカルで安全かつ分かりやすく操作できる GUI アプリケーションを提供します。

---

## 2. 要件ゴール `{@spec:s2}`

### 2.1. 機能要件 `{@spec:s2-1}`

* Homebrew (brew) と安全に連携する SwiftUI macOS アプリケーションを提供します。
  * brew のコマンド実行 (list / info / install / uninstall / update / upgrade / tap / untap 等) を GUI から行えるようにします。
* Brew の未導入ユーザーに対して、安全で理解しやすい導入 UX を提供します。
  * brew が未導入の場合、公式インストール手順に沿って導入をガイドします (自動化オプションあり)。
  * brew の更新 (アップグレード) 処理は、初心者が安全に実行できる UX を提供します (説明付き、自動バックアップ/ロールバックの考慮)。
  * パッケージ一覧・検索・詳細表示・インストール履歴・ログ表示を提供します。
* コアロジックや UI コンポーネント (サイドバー、About ウィンドウ連携等) を再利用可能な Swift Package として整備します。
  * サイドバーは [S2J Source List](https://github.com/stein2nd/s2j-source-list) を用いて実装します。
  * About ウィンドウは [S2J About Window](https://github.com/stein2nd/s2j-about-window) を採用します。

### 2.2. 非機能要件 `{@spec:s2-2}`

* brew の内部実装を再作成しません (CLI をラップします)。
* brew が管理するパッケージの完全な CI 自動テストは本プロジェクトの範囲外です (実環境でのインストールはユーザー端末で行います)。
  * Swift Package (`s2j-cozy-brew`) として管理し、SwiftPM でビルド可能とします。
  * UI は SwiftUI (macOS v15以上を前提とし、必要に応じて `Observation` 等の新 API を利用します)。
  * セキュリティ: brew 実行は、サンドボックス外のプロセス・コールを行うため、権限/経路の取り扱いを厳密にします。
  * ローカライズ対応 (英語・日本語を初期対応とします)。
  * アクセシビリティ (VoiceOver 等) への対応を実装します。
  * CI: GitHub Actions を用いて macOS ビルド・ユニットテストを実行します。

## 3. 準拠仕様 `{@spec:s3}`

### 3.1. 技術スタック `{@spec:s3-1}`

* [COMMON_SPEC.md](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC.md) に準拠します。

### 3.2. 開発ルール `{@spec:s3-2}`

* [COMMON_SPEC.md](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC.md) に準拠します。

### 3.3. 国際化・ローカライズ `{@spec:s3-3}`

* [COMMON_SPEC.md](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC.md) に準拠します。

### 3.4. コーディング規約 `{@spec:s3-4}`

* [COMMON_SPEC.md](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC.md) に準拠します。

### 3.5. デザイン規約 `{@spec:s3-5}`

* [COMMON_SPEC.md](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC.md) に準拠します。

### 3.6. テスト方針 `{@spec:s3-6}`

* [COMMON_SPEC.md](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC.md) に準拠します。

## 4. 個別要件 `{@spec:s4}`

### 4.1. モジュール分割 (推奨) `{@spec:s4-1}`

* **CozyBrewApp (App Target)**

  * 目的:
    * アプリケーション固有のリソース (Assets、Info.plist、App Sandbox/entitlements、メニュー定義、配布設定) を管理します。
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

  * npm と SPM の手順は [dependency_updates.md](dependency_updates.md) を参照してください。
  * SPM 推奨: `npm run swift:ncu` → `npm run swift:ncu:update` → ビルド確認。確定 revision は `Package.resolved` にコミットします。

### 4.2. 主要コンポーネント (アーキテクチャー) `{@spec:s4-2}`

```
`s2j-cozy-brew`/
├─ LICENSE
├─ README.md
├─ Package.swift  # Swift Package 定義
├─ Package.resolved  # 依存関係解決結果
├─ package.json  # Docs Linter 設定
├┬─ docs/  # ドキュメント類
│└─ `SPEC.md`  # 本ドキュメント
├┬─ tools/
│└─ docs-linter  # Git サブモジュール『Docs Linter』
├┬─ scripts/
│├─ swift-deps.sh / spm-pin-diff.sh  # SPM 更新・pin 差分
│├─ sync-app-version.mjs  # package.json ↔ CozyBrewApp (version:sync)
│├─ apply-heading-tags.py  # docs_mod/** + docs/** 見出しタグ (discover_targets)
│├─ lint-periphery.sh  # Periphery (Xcode toolchain 固定)
│├─ release-milestones.sh / release-commit-lib.sh / refresh-committed-xcodeproj.sh / check-release-working-tree.sh
│├─ install-applications.sh / package-release-zip.sh / upload-github-release-asset.sh  # 配布 .app
│├─ link-spm-path-packages-for-ack.mjs  # path: SPM を checkouts に rsync (Acknowledgements 用)
│├─ sync-ack-host-from-package.mjs  # Acknowledgements Components ホスト行を package.json に同期
│├─ trace-ack-sbom.mjs 他  # Acknowledgements SBOM トレース (ack-sbom-license-trace.md)
│├─ test-local_macOS.sh / test-local.sh
│└─ (一覧は [dependency_updates.md](dependency_updates.md) の npm 表・§リリース用補助)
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
│├─ CozyBrewApp.swift  # アプリケーション・エントリーポイント (Homebrew 未検出時のインストール・フロー含む)
│├─ CozyBrewApp.entitlements  # アプリケーション・リソース (作成済み)
│├─ ContentView.swift  # メイン・コンテンツ・ビュー
│├─ Info.plist  # アプリケーション・リソース (作成済み)
│└┬─ Assets.xcassets/  # アプリケーション・リソース (作成済み)
│　├┬─ AppIcon.appiconset
│　│└─ Contents.json
│　└─ Contents.json
├┬ Sources/  # Swift Package ソースコード
│├┬─ CozyBrewCore/  # コア・モジュール (brew バイナリ検出、プロセス実行、インストーラ)
││├─ BrewBinaryLocator.swift  # brew バイナリ検出 (Apple Silicon/Intel 対応)
││├─ BrewInstaller.swift  # Homebrew インストール補助
││├─ BrewProcess.swift  # 非同期 brew コマンド実行ラッパー
││└─ BrewResult.swift  # 実行結果の型定義
│├┬─ CozyBrewService/  # サービス・モジュール (モデル、ViewModel、キャッシュ)
││├─ BrewCache.swift  # JSON キャッシュ機構 (TTL 対応)
││├─ BrewManager.swift  # ObservableObject ViewModel (パッケージ管理、`refreshApplicationState`)
││├─ BrewManager+PackageInfo.swift / BrewManager+TapAndMigration.swift  # info 補完、tap/untap
││├─ BrewInfoTextParser.swift / BrewTapInfo.swift / FormulaDecoding.swift
││├─ BrewCaskTerminalFallback.swift  # Cask ターミナル委譲コマンド・判定
││├─ BrewUserMessage.swift  # 非 L10n 定数 (App Management URL)
││└─ Models.swift  # Formula、Cask、Tap、Package モデル定義
│└┬─ CozyBrewUIComponents/  # UI コンポーネント・モジュール
│　├─ MainWindowView.swift  # メイン・ウィンドウ (macOS 15.0+)
│　├─ S2JSourceListAdapter.swift  # S2J Source List 橋渡し (サイドバー)
│　├─ BrewOperationOverlay.swift  # Upgrade 等のオーバーレイ
│　├─ BrewAlertView.swift  # エラー表示
│　├─ InstallFlowView.swift  # Install 確認シート (一覧・詳細)
│　├─ InstallProgressView.swift  # インストール進捗表示
│　├─ PackageDetailView.swift  # パッケージ詳細表示
│　├─ PackageRowView.swift  # パッケージ一覧の行表示
│　├─ PackageUpgradeFailurePanel.swift  # Upgrade 失敗 (行下)
│　├─ BrewUpgradeTerminalFallbackView.swift  # Copy Command / Run in Terminal
│　├─ BrewTerminalLauncher.swift  # Terminal Apple Events
│　├─ CozyBrewL10n.swift  # ローカライズ API
│　└─ Resources/{en,ja}.lproj/Localizable.strings
└┬─ Tests/  # テストコード
　├─ CozyBrewCoreTests/
　├─ CozyBrewServiceTests/  # `BrewServiceIntegrationTests` 含む
　├─ CozyBrewUIComponentsTests/  # `UISnapshotRenderTests`
　└─ CozyBrewUITests/  # XCUITest (Xcode、`project.yml`)
```

**依存パッケージ** (Package.swift で定義)
* `s2j-source-list` - サイドバー実装用 (GitHub から取得)
* `s2j-about-window` - About ウィンドウ実装用 (GitHub から取得)

### 4.3. 詳細設計 `{@spec:s4-3}`

### 4.3.1. マイグレーションと互換性 / Cakebrew からの留意点 `{@spec:s4-3-1}`

* Cakebrew は Objective-C / AppKit 実装です。そのため、UI ロジックをそのまま移植せず、**概念 (機能) を再解釈** して SwiftUI に適した状態駆動の設計に変換します。
* Cakebrew のコード (Objective-C) でのライセンス、リソース (アイコン、翻訳) を確認し、再利用条件を満たします。
* Cakebrew の preferences やインストール履歴を引き継ぐ場合:
  * 初回起動時に `Cakebrew` の設定ファイル (保存場所や形式) を検出し、移行ウィザードを表示します (オプション)。

### 4.3.2. About Window `{@spec:s4-3-2}`

* [S2J About Window](https://github.com/stein2nd/s2j-about-window) (v3.0.0以降) の `AboutView` を組込みます (SwiftUI `Window(id: about-cozy-brew)`)。
* **`CozyBrewAboutHostView`**: `CozyBrewAbout` のリソース名・`CozyBrewL10n` 本文を S2J `AboutView` / `AboutHeaderOptions` に渡すホスト。`import S2JAboutWindow` はここに集約 (`CozyBrewApp.swift` は `CozyBrewAboutHostView()` のみ)。
* メニュー **About CozyBrew** から `openWindow(id: about-cozy-brew)` → 上記ホスト経由の About (SwiftUI `Window`、中央配置)。`.sheet` は使いません。
* ヘッダー: Dock と同じアプリケーション・アイコン、`appName` / `Info.plist` のバージョン (任意ビルド番号)、著作権。`AboutHeaderOptions` で `classicHorizontal` + `showBuildNumber`。
* 本文: `CozyBrewL10n.aboutMarkdown` + 区切り + `aboutAcknowledgementsGuidance` (謝辞ボタン・`ACKNOWLEDGEMENTS.md` / `ACKNOWLEDGEMENTS.notice.json`・「ライセンス…」の案内。en/ja `Localizable.strings`)。GitHub は下段 **`primaryLink`**。
* **License** / **Acknowledgements**: バンドル `LICENSE.txt`、`ACKNOWLEDGEMENTS.md`、**`ACKNOWLEDGEMENTS.notice.json`** (**ADR-008** D4) を About から表示。謝辞の **ボイラープレート文言** は JSON + [**s2j-about-window**](https://github.com/stein2nd/s2j-about-window) の `notice.*` **表示時** l10n (`Locale.preferredLanguages` / アプリケーション単位の言語。`Package.resolved` の有無や `path:` SPM とは無関係)。コンポーネント表のパッケージ名・ライセンス条文は生成物のまま。v3.0.0以降は Textual によりテーブル表示に対応。

### 4.3.3. BrewCore (s2j-cozy-brew / CozyBrewCore) `{@spec:s4-3-3}`

* **機能**
  * brew バイナリ検出 (`BrewBinaryLocator`):
    * Apple Silicon (`/opt/homebrew/bin/brew`) と Intel (`/usr/local/bin/brew`) を判定し、`which brew` の代替として機能します。環境 PATH の補正ロジックを実装します。
  * `Process` コマンド実行ラッパー (`BrewCommand` / `BrewProcess`):
    * brew 実行、環境 PATH 解決、出力エンコーディング、エラー処理を一元化します。
    * `/usr/bin/env brew ...` を非同期に実行し stdout/stderr/exitCode を返します。標準入出力をストリームに流すため、リアルタイム・ログに対応します。
  * 権限・実行コンテキスト管理:
    * brew の実行ユーザー権限、環境変数 (HOMEBREW_PREFIX) を把握します。
  * インストーラ (`BrewInstaller`):
    * brew 未導入時の公式インストール・スクリプトの実行補助を行います (ユーザー許諾確認、ログ表示、失敗時の対処説明を含みます)。
    * 導入スクリプト実行ロジックを実装します (ユーザー承認の UI フローが前提)。

* **API 設計 (例)**

```swift
public struct BrewResult { public let stdout: String; public let stderr: String; public let code: Int32 }

public final class BrewProcess {
    public static func run(_ args: [String], environment: [String:String]? = nil) async throws -> BrewResult
}
```

**例: BrewCommand (非同期)**

```swift
struct BrewCommand {
    static func run(_ args: [String], env: [String:String]? = nil) async throws -> (stdout: String, stderr: String, exitCode: Int32) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = ["brew"] + args
        if let env = env { process.environment = env }

        let outPipe = Pipe()
        let errPipe = Pipe()
        process.standardOutput = outPipe
        process.standardError = errPipe

        try process.run()
        process.waitUntilExit()

        let out = String(data: outPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        let err = String(data: errPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        return (out, err, process.terminationStatus)
    }
}
```

### 4.3.4. BrewService (s2j-cozy-brew / CozyBrewService) `{@spec:s4-3-4}`

* **機能**
  * `Package` / `Formula` / `Cask` / `Tap` を表現する `Codable` モデルを実装します (`brew info --json=v2` の構造に合わせます)。
  * キャッシュ機構 (`BrewCache`):
    * JSON とローカル DB (軽量: SQLite or realm or simple file) によるキャッシュ管理を実装します。
    * ローカル JSON キャッシュ + TTL を持たせます。オプションで SQLite (GRDB 等) を選択可能とします。
  * Manager / ViewModel (`BrewManager`: `ObservableObject`):
    * ViewModel 層への公開 API (`@Published var installed: [Package]` など) を提供します。
    * UI 側に `@Published` プロパティで状態を公開します (installed, outdated, taps, searchResults など)。
    * `refreshApplicationState()` で `brew update` のあと Installed / Outdated / Taps を再取得します。`packageInfo` は JSON + プレーン `brew info` を併用します。
  * Installer / Upgrader:
    * インストール、アンインストール、アップデートの実行と進行管理を実装します。

* **失敗ハンドリング**
  * ユーザー向けメッセージ翻訳レイヤを挟みます (dev message → friendly message)。
  * 詳細ログは UI から "Show log" で閲覧可能です。

### 4.3.5. BrewUIComponents (s2j-cozy-brew / CozyBrewUIComponents) `{@spec:s4-3-5}`

* **UI 要素**
  * `PackageRowView`:
    * アイコン、名前、バージョン、バッジ表示 (アップデート有無)、インストール/アンインストール・ボタンを表示します。
  * `PackageDetailView`:
    * `brew info --json=v2` + プレーン `brew info` 補完 (Installed Versions / Options / Analytics / Recursive Runtime)、依存関係、README (Markdown)、ホームページ・リンク。詳細表示中は一覧の検索バーを非表示にします。
  * `InstallProgressView`:
    * ログストリーム、キャンセルボタンを表示します。
  * `BrewAlertView`:
    * friendly error + raw log toggle を表示します。
  * `MainWindowView` → `MainWorkspaceShell`:
    * Sidebar (S2J Source List) + `BrewWorkspaceDetail` (一覧 Pane、検索、カタログページバー)。骨格は [workspace_shell_spec.md](workspace_shell_spec.md)。
  * `InstallFlowView`:
    * Install 操作の確認シート (一覧・詳細)。進行状況・失敗表示。uninstall / 単体 upgrade は行/詳細から直実行。
  * `BrewOperationOverlay`:
    * Upgrade 等の blocking オーバーレイを表示します。
  * **Settings / Homebrew 環境 (ゲート外・実装済み):**
    * **A.** macOS **Settings…** (`CozyBrewSettingsView`) — Cozy Brew 専用 ([ux_flows_spec.md §6.1](ux_flows_spec.md))。
    * **B.** **Homebrew 環境** — `brew config` 等の read-only ([ux_flows_spec.md §6.2](ux_flows_spec.md)、[brew_integration_spec.md §11](brew_integration_spec.md))。

* **サイドバー**
  * `S2JSourceListAdapter` / `CozyBrewSourceListSidebar` が `S2JSourceList.SidebarView` を **`MainWorkspaceShell`** に載せます (`MainWindowView` は移行シート等の chrome)。骨格は [workspace_shell_spec.md](workspace_shell_spec.md) (`s2j-source-list` v2.0.14以降)。
    * フェーズ1 (実装済み): フラット6セクション、Warnings オレンジバッジ (`customRowContent`)。
    * フェーズ2 (実装済み): トップレベル **Warnings** → **Environment** → **Security**、`SourceItem.group` で **Installed packages** (Installed / Outdated / History)、**Taps**、**Catalog** (Formulae / Casks)。

### 4.3.6. CozyBrew App Target `{@spec:s4-3-6}`

* **責務**
  * アプリケーション・メニュー、環境設定、アプリケーション・レベルの権限設定と Info.plist を管理します。
  * ビルド設定として、配布用のコード署名 / notarize などを実施します。
  * ローカルユーザーデータの保存 (UserDefaults や App Group 選択に伴う設計) を実装します。

* **エントリー (例)**

```swift
@main
struct CozyBrewApp: App {
    @StateObject private var manager = BrewManager()
    @Environment(\.openWindow) private var openWindow

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(manager)
        }
        Window("About", id: "about-cozy-brew") {
            AboutView(/* CozyBrewAbout リソース */)
        }
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("About CozyBrew") {
                    openWindow(id: "about-cozy-brew")
                }
            }
        }
    }
}
```

### 4.3.7. パッケージ記述例 (Package.swift 抜粋) `{@spec:s4-3-7}`

```swift
// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "s2j-cozy-brew",
    platforms: [.macOS("15.0")],
    products: [
        .library(name: "CozyBrewCore", targets: ["CozyBrewCore"]),
        .library(name: "CozyBrewService", targets: ["CozyBrewService"]),
        .library(name: "CozyBrewUIComponents", targets: ["CozyBrewUIComponents"]),
    ],
    dependencies: [
        // S2J packages (本番アプリケーションは XcodeGen の CozyBrewApp ターゲット)
        .package(url: "https://github.com/stein2nd/s2j-source-list.git", branch: "main"),
        .package(url: "https://github.com/stein2nd/s2j-about-window.git", branch: "main"),
    ],
    targets: [
        .target(name: "CozyBrewCore", dependencies: []),
        .target(name: "CozyBrewService", dependencies: ["CozyBrewCore"]),
        .target(
            name: "CozyBrewUIComponents",
            dependencies: [
                "CozyBrewService",
                .product(name: "S2JSourceList", package: "s2j-source-list"),
                .product(name: "S2JAboutWindow", package: "s2j-about-window"),
            ]
        ),
        .testTarget(name: "CozyBrewCoreTests", dependencies: ["CozyBrewCore"]),
        .testTarget(name: "CozyBrewServiceTests", dependencies: ["CozyBrewService", "CozyBrewCore"])
    ]
)
```

### 4.3.8. UX フロー (主要ケース) `{@spec:s4-3-8}`

### 4.3.8.1. 初回起動 `{@spec:s4-3-8-1}`

1. アプリケーション起動 → BrewBinaryLocator で、Brew を検出します。
2. 未導入:
  * ユーザーに「Homebrew が見つかりません」と表示し、導入手順を説明します (なぜ必要か、ダウンロード元、必要な権限)。
   * "Install Homebrew" ボタンで公式インストール・スクリプト (`/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"`) を実行するオプションを提示します。
   * セキュリティ注意喚起と、必要な権限 (パスワード入力) を明記します。
   * ユーザー選択で、公式スクリプトを実行します (実行中はログをリアルタイム表示します)。
   * インストール成功後、環境を再検出し BrewManager を初期化します (brew パスを検出しサービスを起動します)。
3. 導入済:
  * バージョン取得と、Apple Silicon / Intel に応じた PATH 設定を検証します。
  * `brew update` の実行案内 (自動 or 手動選択)。「初心者向けの説明 (何が起きるか)」を表示します。

**設計上の注意**:
  * 自動導入は *opt-in*、つまり、ユーザー承諾必須です。強制的な sudo は避けます。
  * スクリプトの実行は標準出力で行います。エラーをリアルタイム表示し、失敗時のログ保存を行います。
  * インストール中は明確な進捗とロールバック手順を表示します。

### 4.3.8.2. 一般的フロー (パッケージ操作) `{@spec:s4-3-8-2}`

* 検索 → 一覧 → 詳細 → Install / Uninstall / Upgrade を実行します。
  * インストールを含む各操作は、非同期でプログレス表示し、完了/失敗通知を UI に反映します (キャンセル可能とします)。
* Upgrade All は明確な確認プロンプトを表示します (依存関係の大きな変更に対する注意喚起)。
* 失敗時は CLI のエラーメッセージをフレンドリーな文に意訳して提示しつつ、"Show raw log" も表示します。

### 4.4. セキュリティ / 権限 / プライバシー `{@spec:s4-4}`

* **実行権限**:
  * brew 自体は通常ユーザー権限で動作します。sudo を要求しない設計をまず目指します (brew は通常 sudo を要求しません)。
* **スクリプト実行**:
  * 公式インストール・スクリプトはネットワークから取得するため、その実行は、**ユーザーの明示的承諾** を必須とします。ダウンロード先 URL は固定し、ユーザーに提示します。
  * 実行ログはローカルに保存し、ユーザーに提示しますが、デフォルトで送信しません (クラッシュ/クラッシュログ等も同様です)。
* **プライバシー**:
  * デフォルトでテレメトリ/クラッシュ・レポートはオフです。送る場合は opt-in にします。
  * もし匿名統計を送る場合は opt-in の設定を提供し、プライバシーポリシーを同梱します。

### 4.5. アクセシビリティとローカライズ `{@spec:s4-5}`

* 初期ロケール:
  * 英語 (en) / 日本語 (ja)。`Localizable.strings` を `CozyBrewUIComponents` に配置 (`CozyBrewL10n`)。macOS **優先する言語** に UI を追従 ([security_spec.md §4.1](security_spec.md#41-ローカライズ-security_specs4-1))。`Localizable.stringsdict` は未。
* UI (すべてのインタラクティブ要素) には、VoiceOver 対応の AccessibilityLabel を必ず設定します。
* コントラストとフォントサイズ可変 (Dynamic Type 相当) を考慮した配色とレイアウト (macOS システム設定に準拠します)。

---

## 5. デザイン・チップ (Cozy ブランド) `{@spec:s5}`

* ロゴ: 角丸、シンプルなカップ/湯気モチーフ (前出の CozyBrew ロゴ案を参照します)。
* アプリケーション・アイコン: 1024×1024px PNG / SVG を用意します。
* 配色: ベース色 (Warm beige + Deep brown) に、小さなアクセント色 (ソフトブルーやミント) を検討します。
* フォント: SF Rounded 系か Nunito。UI では Apple の San Francisco を優先し、ブランディング用ロゴで丸みフォントを使用します。

## 6. テスト戦略 `{@spec:s6}`

* **ユニットテスト** (swift test):
  * BrewCore (コマンド構築・パース)、BrewService (JSON パース)、ViewModel ロジックをテストします。
* **擬似 Integration テスト (モック & フェイク)**:
  * `brew` コマンド呼び出しは (実際に呼ばずに) モック可能なインターフェイスを提供して CI 上で deterministic な (エンド・ツー・エンドの振る舞い確認) テストを実行します。
* **UI テスト**:
  * XCUITest による主要フロー (起動、検索、インストールフロー) を自動化します。ただし brew 実行は実機環境ではモックかスキップして実行します。

## 7. CI / CD `{@spec:s7}`

* Swift Package のビルド成果物 (バイナリ / XCFramework) は Git 管理対象外です。
* Tag ルール:
  * `vMAJOR.MINOR.PATCH`
* **GitHub Actions**:
  * ワークフロー (macOS runner) で `swift build` / `swift test` を実行します。
  * Pull Request に対して Swift テスト・ビルド確認と、Markdown の Docs Linter を実行します。
  * Node.js v20非推奨に合わせ、Action は Node.js v24対応版を使用します (`actions/checkout@v5`、`codecov/codecov-action@v7`、`actions/upload-artifact@v6`、`docs-lint` は Node.js v24)。
* **Release**:
  * Xcode の Archive を利用したビルド `xcodebuild` (Universal Binary 推奨) を実行します。
  * Notarize / Notarization ステップは手順化します (可能なら自動化スクリプトを提供します)。
  * 生成されたリリース用ビルドは、Artifacts として管理します。
  * リリース・アセット: ソース + API Reference ドキュメントを含みます。

## 8. 開発スケジュール (提案) `{@spec:s8}`

* フェーズ0 (1–2週間): 仕様確定、リポジトリ骨組み、Package レイアウト、BrewCore 基本実装
* フェーズ1 (3–6週間): BrewService / Model の実装、キャッシュ、サンプル UI (一覧・検索)
* フェーズ2 (3–5週間): 詳細ビュー、インストール・フロー、S2J Source List / S2J About 統合
* フェーズ3 (2–4週間): ローカライズ、アクセシビリティ、テスト整備、CI 設定
* フェーズ4 (1–2週間): CI/Release build、Notarize、リリース準備

## 9. 開発上のチェックリスト (短縮) `{@spec:s9}`

日常開発および **配布リリース** の入口。詳細手順は [dependency_updates.md](dependency_updates.md)、索引は [status.md](status.md)。

**Must (実装済み — 回帰確認用)**

* ✅ `BrewBinaryLocator` / `BrewProcess` / `BrewManager` — 一覧、操作、`brew doctor` / カタログ HTTP、`fetchEnvironmentSnapshot`
* ✅ `MainWorkspaceShell` + **Warnings → Environment → Security** — Outdated / Taps / Formulae Catalog、Casks Catalog / History
* ✅ **Maintenance Store** (`group.com.s2j.maintenance`) — `slices.brew` 三軸 merge、`brew vulns`、Security 確認済み UI (vulns 軸)
* ✅ Custom URL **`s2j-cozy-brew://open/security`** (`SingleInstanceLaunchGuard` と併用)
* ✅ **S2J Cozy Brew** ブランド — `CFBundleDisplayName`、en/ja `CozyBrewL10n` (Cask アップグレード失敗意訳・オーバーレイ含む)、About / メニュー
* ✅ `S2JSourceListAdapter`、`InstallFlowView`、Upgrade All 確認、`npm run lint:swift` / `npm run test:local:macOS`
* ✅ CI — `swift-test.yml`、`docs-lint.yml`、`swift-quality.yml` (`version:check` + `lint:swift`)

**配布リリース前 (`package.json` の `version` / `buildNumber` が正本)**

1. SPM — `swift:ncu` → 必要なら `swift:ncu:update` / `swift:install` → **`npm run release:after-spm-update`**
2. バージョン — `version:sync` (または `version:bump-build`) → **`npm run release:before-release-build`**
3. 配布ビルド — **`npm run release:build-distribution`** (`build:release` + `ack:generate` + Acknowledgements ホスト行同期)。**`release:check-commit-paths`** の案内どおりコミット
4. 公開 — CHANGELOG → **`npm run release:before-tag-push`** (`check-release-working-tree --require-clean`) → `git push` / `git tag v*` / `gh release create`
5. 資産 — **`npm run release:upload-github-asset`** (`S2J-Cozy-Brew-<version>-macOS.zip` を同タグの GitHub Release に添付)

## 11. 実装状況サマリー `{@spec:s11}`

本章では、「現在の実装状況」を記載します。一覧だけ見る場合は [status.md](status.md) を入口にしてください (本章が詳細の正本です)。

**主要な成果**:

### 11.1. 完全実装済み機能 (100% 完了) `{@spec:s11-1}`

#### 11.1.1. Swift Package 基盤 `{@spec:s11-1-1}`
* ✅ `Package.swift` - Swift Package 定義 (CozyBrewCore、CozyBrewService、CozyBrewUIComponents)
  * ✅ `swift-tools-version: 6.0` に更新済み (Swift v6.3.x 対応)
* ✅ 依存関係の管理 (`s2j-source-list` / `s2j-about-window` とも **`main` 追従**、`Package.resolved` で revision 固定)
* ✅ 依存関係の更新スクリプト (`swift:ncu` / `swift:ncu:update` / `swift:install`、`scripts/swift-deps.sh`、手順は [dependency_updates.md](dependency_updates.md))
* ✅ ローカル Swift 品質チェック (`package.json` の `lint:swift` / `lint:build`、`CozyBrewApp` スキーム、`.swiftlint.yml` / [`.periphery.yml`](../.periphery.yml) (`retain_swift_ui_previews` / `retain_unused_imported_modules: S2JAboutWindow` / `exclude_targets`) / `.swift-version`)。`lint:swift` は `lint:maintenance-app-group` (App Group 正本) を含む。`lint:periphery` は [`scripts/lint-periphery.sh`](../scripts/lint-periphery.sh) で Xcode toolchain / IndexStore を固定 (swiftly の PATH 衝突回避。§11.1.7)
* ✅ リリース補助 (`release-milestones.sh`、`release-commit-lib.sh` 系、`sync-app-version.mjs`、`spm-pin-diff.sh`。手順 [dependency_updates.md](dependency_updates.md))
* ✅ ビルド成功確認

#### 11.1.2. CozyBrewCore モジュール `{@spec:s11-1-2}`
* ✅ `BrewBinaryLocator` - brew バイナリ検出 (Apple Silicon `/opt/homebrew/bin/brew`、Intel `/usr/local/bin/brew`、`which brew` フォールバック)
* ✅ `BrewProcess` - 非同期 brew コマンド実行ラッパー (環境変数に対応、stdout/stderr 分離)
* ✅ `BrewInstaller` - Homebrew インストール補助 (リアルタイム・ログ出力対応)
* ✅ `BrewResult` - 実行結果の型定義

#### 11.1.3. CozyBrewService モジュール `{@spec:s11-1-3}`
* ✅ `Models` - Formula、Cask、Tap、Package モデル定義 (Codable 準拠、`brew info --json=v2` 対応)
* ✅ `BrewManager` - ObservableObject ViewModel (@MainActor、非同期処理)
  * ✅ インストール済みパッケージ一覧取得
  * ✅ アップデート可能パッケージ一覧取得
  * ✅ Tap 一覧取得
  * ✅ パッケージ検索
  * ✅ インストール/アンインストール/アップグレード操作
  * ✅ `update()` (`brew update` のみ) と `refreshApplicationState()` (Installed 系ツールバー Refresh: update + 一覧再取得)
  * ✅ `refreshCatalogFormulae()` / `refreshCatalogCasks()` — Formulae / Casks 専用 (HTTP、キャッシュ TTL、サイドバー / ツールバー / 初回 `.task`)
  * ✅ `BrewCaskTerminalFallback` + UI 層 `CozyBrewL10n.upgradeFailure` (旧 `BrewUserMessage` 意訳は App Management URL のみ Service に残置)
  * ✅ Formulae / Casks カタログ取得・キャッシュ・ページ用スナップショット API (`BrewFormulaeAPIClient`、`BrewCatalog` / パース、`catalog*Count(for:)`)
  * ✅ `brew doctor` 警告一覧 (Warnings タブ)
  * ✅ `fetchEnvironmentSnapshot` — Homebrew 環境画面用 (`BrewEnvironmentFetcher`)
  * ✅ **Maintenance Store / Security** — 外部 SPM `S2JMaintenanceStore`、`MaintenanceSnapshotMerger`、`brew vulns --json`、`refreshSecuritySnapshot`、`slices.brew` 三軸 merge、`acknowledgeBrewVulns` ([maintenance-sharing-spec.md](maintenance-sharing-spec.md)、[brew-vulns-spec.md](brew-vulns-spec.md))
* ✅ `BrewCache` - JSON キャッシュ機構 (TTL 対応、メタデータ管理、`directoryURL` 公開)
* ✅ `BrewEnvironmentInfo` / `CozyBrewAppSettings` — 環境 read-only 取得、Settings 用 `UserDefaults` (テレメトリ opt-in 等)

#### 11.1.4. CozyBrewUIComponents モジュール `{@spec:s11-1-4}`
* ✅ `PackageRowView` - パッケージ一覧の行表示 (アイコン、バッジ、アクションボタン)
* ✅ `PackageDetailView` - パッケージ詳細 (`brew info` 補完セクション、README、ホームページ、アクションボタン。詳細中は検索バー非表示)
* ✅ `InstallProgressView` - インストール進捗表示 (ログストリーム、キャンセルボタン)
* ✅ `BrewAlertView` - エラー表示 (friendly メッセージ + raw log toggle)
* ✅ `MainWorkspaceShell` / `BrewWorkspaceDetail` — メイン UI 骨格 (CLI Manager 同型、`NavigationSplitView`、Formulae/Casks カタログ・ページバー件数・検索、Refresh 分岐)。`MainWindowView` は chrome
* ✅ `SourceListCountBadgeFormat` / `BrewManager+CatalogBadge` — サイドバー Formulae / Casks バッジ (ページ区分合計、10,000件超は圧縮)
* ✅ `S2JSourceListAdapter` / `CozyBrewSourceListSidebar` - サイドバーを `S2JSourceList` に橋渡し (固定 UUID レジストリ、Warnings 行 `customRowContent`、`s2j-source-list` v2.0.14以降)
* ✅ `BrewOperationOverlay` - 一覧/詳細での Upgrade 等の blocking オーバーレイ (`passwordFriendly` 等)
* ✅ `PackageUpgradeFailurePanel` / `BrewUpgradeTerminalFallbackView` / `BrewTerminalLauncher` - Cask Upgrade 失敗時の行下パネルとターミナル委譲 (文言は `CozyBrewL10n` + `CozyBrewL10n+UpgradeFailure`)
* ✅ `InstallFlowView` - 一覧・詳細の **Install** からシート表示 (確認 → 進行/失敗)。uninstall / 単体 upgrade は `PackageRowView` / `PackageDetailView` から直実行 (§11.3.4)
* ✅ S2J Source List **フェーズ2** - `SourceItem.group` で Installed packages / Catalog 階層 (`S2JSourceListAdapter.makeRootItems`)
* ✅ `CozyBrewSettingsView` / `BrewEnvironmentDetailView` — Settings (⌘,) とメイン **Environment** サイドバー (⇧⌘ E → `cozyBrewNavigateToEnvironment`、G6/G7)

#### 11.1.5. CozyBrewApp Target `{@spec:s11-1-5}`
* ✅ `CozyBrewApp.swift` - アプリケーション・エントリーポイント
  * ✅ Homebrew 未検出時のインストールフロー実装
  * ✅ 自動インストールオプション (opt-in)
  * ✅ About ウィンドウ (`CozyBrewAbout.swift` + `CozyBrewAboutHostView` + S2J `AboutView` / `Window(id: about-cozy-brew)`)
  * ✅ Settings シーン (`CozyBrewSettingsView`)。メニュー **Homebrew 環境…** (⇧⌘ E) は独立 `Window` を開かずメインの Environment を選択
  * ✅ License / Acknowledgements (`LICENSE.txt` / `ACKNOWLEDGEMENTS.md` / `ACKNOWLEDGEMENTS.notice.json` バンドル、About 内表示・表示時 l10n)。`ack:generate` は [`link-spm-path-packages-for-ack.mjs`](../scripts/link-spm-path-packages-for-ack.mjs) (`path`: SPM 時) → generate → `sync-ack-host-from-package.mjs` でホスト行 Version を `package.json` に同期 ([dependency_updates.md](dependency_updates.md) の `ack:generate` / ローカル monorepo 節)
  * ✅ ブランド **S2J Cozy Brew** — `CFBundleDisplayName`、配布パス `/Applications/S2J Cozy Brew.app` (`install-applications.sh`)
  * ✅ Custom URL — `s2j-cozy-brew://open/security` → `cozyBrewNavigateToSecurity` (Outdated / Warnings は [#23](https://github.com/stein2nd/s2j-cozy-brew/issues/23))
  * ✅ `AppDelegate` クラスの実装 - macOS アプリケーションのライフサイクル管理
  * ✅ `SingleInstanceLaunchGuard` + `LSMultipleInstancesProhibited` — 二重起動時は既存インスタンスを前面化して終了 (`npm run lint:single-instance-policy`)
    * ✅ `applicationDidFinishLaunching` - アプリケーション起動時にウィンドウを前面に表示
    * ✅ `applicationShouldHandleReopen` - Dock アイコンクリック時にウィンドウを表示
    * ✅ `@NSApplicationDelegateAdaptor` を使用して SwiftUI アプリケーションに統合
* ✅ `ContentView.swift` - メインコンテンツビュー
  * ✅ ウィンドウ表示の改善 (`onAppear` でウィンドウを確実に前面に表示)
* ✅ `s2j-cozy-brew.xcodeproj` - Xcode プロジェクトファイル (XcodeGen で生成)
* ✅ `Info.plist` - アプリケーション情報設定
* ✅ `Assets.xcassets` - アセットカタログ (`AppIcon.appiconset` 含む Dock 用アイコン)
* ✅ `CozyBrewApp.entitlements` - アプリケーション権限設定

#### 11.1.6. テストコード `{@spec:s11-1-6}`
* ✅ `CozyBrewCoreTests` - BrewBinaryLocator、BrewProcess の基本テスト
* ✅ `CozyBrewServiceTests` - Models、BrewCache、カタログ API、`brew doctor`、`BrewServiceIntegrationTests`、`BrewEnvironmentFetcherTests`、`CozyBrewAppSettingsTests`
* ✅ `CozyBrewUIComponentsTests` — `UISnapshotRenderTests`、`SourceListCountBadgeFormatTests`、`UpgradeFailureMessagingTests`
* ✅ `CozyBrewUITests` - macOS UI スモーク (ローカル。正本 [testing_spec.md](testing_spec.md))
* ✅ リリース資産 — `release:build-distribution` / `release:package-zip` / `release:upload-github-asset` (GitHub Release への `.app` zip、[dependency_updates.md](dependency_updates.md))

#### 11.1.7. CI/CD ワークフロー `{@spec:s11-1-7}`
* ✅ `.github/workflows/swift-test.yml` - Swift テスト・ワークフロー
  * ✅ `test-macos` ジョブ: Swift Package テスト (`swift test --enable-code-coverage`)
    * ✅ `actions/checkout@v5`、`codecov/codecov-action@v7` (`files: .build/coverage/coverage.xml`)
    * ✅ コード・カバレッジの Codecov へのアップロード (`macos` フラグ)
  * ✅ `build-release` ジョブ: リリース・ビルド (`swift build -c release`)
    * ✅ `actions/checkout@v5`、`actions/upload-artifact@v6`
    * ✅ ビルド成果物のアップロード (Artifacts)
    * ✅ `test-macos` ジョブの成功後に実行
* ✅ `.github/workflows/docs-lint.yml` - ドキュメント・リント・ワークフロー
  * ✅ `lint-docs` ジョブ: Markdown ドキュメントの表記揺れ検出 (`@s2j/docs-linter`)
    * ✅ `actions/checkout@v5`、Node.js v24 (`actions/setup-node@v5`)、Runner `ubuntu-24.04`
    * ✅ `npm ci` と `npm run lint:docs` (`README.md`、`CHANGELOG.md`、`docs/**/*.md`)
* ✅ `.github/workflows/swift-quality.yml` - Swift 品質・バージョン同期チェック (正本: リポジトリ直下の YAML)
  * ✅ `version-check` ジョブ (`ubuntu-24.04`): `npm ci` → `npm run version:check` (`package.json` と `project.yml` / `Info.plist` の同期)
  * ✅ `lint-swift` ジョブ (`macos-latest`):
    * `maxim-lobanov/setup-xcode@v1` (`latest-stable`) のあと、`DYLD_LIBRARY_PATH` に `$(xcode-select -p)/Toolchains/XcodeDefault.xctoolchain/usr/lib` を設定 (Periphery が IndexStore を読むため)
    * Homebrew: `xcodegen` / `swiftlint` / `swiftformat`
    * Periphery **3.8.0**: [GitHub Release](https://github.com/peripheryapp/periphery/releases) zip を `$(brew --prefix)/bin/periphery` に配置。Homebrew core formula は upstream アーカイブで deprecated 注釈が出るほか、Release 直置きだけでは runner 上で `libIndexStore.dylib` が解決できないことがあるため、formula/cask/`/usr/local/bin` 直置きは CI では採用しない
    * `npm ci` → `npm run lint:swift` (`xcode:generate` → `lint:maintenance-app-group` → SwiftLint → SwiftFormat → `lint-periphery.sh`)
  * ✅ **ローカルとの整合**: 上記 `lint-swift` と同じ `npm run lint:swift` を開発 Mac でも実行。Periphery だけは [`lint-periphery.sh`](../scripts/lint-periphery.sh) が CI の `DYLD_LIBRARY_PATH` + Xcode `swift` と同型の環境を組み立てる ([dependency_updates §Periphery](dependency_updates.md#periphery-ローカル-vs-ci))
* ✅ `scripts/test-local.sh` - ローカル・テスト実行スクリプト (統合版)
  * ✅ macOS/iPadOS 対応の汎用スクリプト
  * ✅ Swift Package テストの実行
  * ✅ Xcode プロジェクト生成とテスト (`project.yml` が存在する場合に自動有効化)
  * ✅ iOS/iPadOS シミュレーターでのテスト (オプション)
  * ✅ 環境変数によるカスタマイズ対応 (`SCHEME_NAME`、`ENABLE_XCODE_PROJECT`、`XCODEGEN_AUTO_INSTALL` など)
  * ✅ Package.swift からのデフォルト値自動検出
  * ✅ 優先順位: 1. コマンドライン引数 (npm スクリプトからの引数含む) > 2. 自動検出 (Package.swift から) > 3. 環境変数 > 4. デフォルト値

### 11.2. ほとんど実装済み機能 (85-95% 完了) `{@spec:s11-2}`

2026-12-05時点で該当なし (v1.2.0時点の Must / Should は [status.md](status.md) で100% 追跡)。

### 11.3. 未実装機能 `{@spec:s11-3}`

#### 11.3.1. ローカライズ `{@spec:s11-3-1}`
* ✅ 英語 (en) / 日本語 (ja) — `Sources/CozyBrewUIComponents/Resources/{en,ja}.lproj/Localizable.strings`
* ✅ `CozyBrewL10n` 経由で主要 UI 文言を参照。macOS **優先する言語** (`Locale.preferredLanguages`) + `CFBundleLocalizations` (`en`,`ja`) + framework 内 locale 解決 ([security_spec.md §4.1](security_spec.md#41-ローカライズ-security_specs4-1))
* ⚠️ `Localizable.stringsdict`、複数形、残存の英語ハードコード (`BrewNotAvailableView`、一部メニュー、外部 SPM About 文言など) は §12 (Backlog)

#### 11.3.2. CI/CD `{@spec:s11-3-2}`

§11.1.7と同一。GitHub Actions 三系統 + ローカル `test-local.sh` は **完了**。配布用 `.app` zip の GitHub Release 添付は **手動** `release:upload-github-asset` (notarize / CI 自動アップロードは Backlog、[status.md §ゲート外 G1](status.md))。

#### 11.3.3. その他 `{@spec:s11-3-3}`
* ✅ Cakebrew からの設定移行 (`CakebrewMigration`、オプション)
* ✅ 主要画面の VoiceOver 対応 (`accessibilityLabel`、オーバーレイ `.isModal`)。細部・キーボードショートカットは §12.2.1Backlog
* ⚠️ UI ゴールデンスナップショット (ピクセル一致) は未採用。`UISnapshotRenderTests` でレンダリング・メトリクス検証のみ

#### 11.3.4. パッケージ操作 UI (`InstallFlowView` 統合) `{@spec:s11-3-4}`
* ✅ **Install** — `InstallFlowView` シート (一覧・詳細)
* ⚠️ **Uninstall / 単体 Upgrade** — 確認ダイアログなしで直実行 (`BrewOperationOverlay` は Upgrade 中心)
* ✅ **Upgrade All** — Outdated ツールバー + 確認ダイアログ → `upgradeAll`
* ❌ 全操作を `InstallFlowView` 相当に統一するエクステンション (ログストリーム・ロールバック案内の共通化) — Backlog

### 11.4. 実装完了率 `{@spec:s11-4}`

**実装完了率の算出方法**:
* 各カテゴリーを0% (未実装)、50% (部分実装)、100% (完全実装) で評価します。
* 下表の **9カテゴリー** の算術平均を全体完了率とします (重み付けは均等)。
* 再計算日の前提: **v1.2.0** (2026-12-05) — Workspace Shell、Maintenance Store / Security (#21/#22)、単一プロセス、**S2J Cozy Brew** ブランド、Cask アップグレード L10n、GitHub Release zip 手順まで反映。正本バージョンは `package.json` **1.2.0**。

**カテゴリー別完了率** (2026-12-05時点):

| カテゴリー | 完了率 | 備考 |
| --- | --- | --- |
| Swift Package 基盤 | 100% | `Package.swift`、SPM pin、`swift:ncu*`、`lint:swift` (`lint:maintenance-app-group` / `lint:single-instance-policy` 含む)、`release:*` マイルストーン |
| CozyBrewCore | 100% | 全機能を実装済み |
| CozyBrewService | 100% | カタログ、`brew doctor`、Maintenance merge / vulns コア |
| CozyBrewUIComponents | 100% | Workspace Shell、Upgrade 失敗 L10n、Catalog バッジ、Environment / Security UI |
| CozyBrewApp Target | 100% | **S2J Cozy Brew**、`s2j-cozy-brew.xcodeproj`、Custom URL `open/security`、単一プロセス |
| テストコード | 100% | UT + 統合 + `UpgradeFailureMessagingTests` + ローカル XCUITest ([testing_spec.md](testing_spec.md)) |
| ローカライズ | 100% | en/ja + Cask アップグレード周辺 (§11.3.1の残り文言は Backlog) |
| CI/CD | 100% | `swift-test` + `docs-lint` + `swift-quality` |
| Xcode プロジェクト | 100% | XcodeGen、`CozyBrewApp` スキーム、`npm run xcode:generate` |

**全体実装の完了率**:

\[
\frac{100 + 100 + 100 + 100 + 100 + 100 + 100 + 100 + 100}{9} = 100\%
\]

**100%** (テストコードエクステンションを含むカテゴリー平均)

* **カテゴリー平均**: 9区分すべて100% (テストエクステンション・初期 L10n を反映)
* **Should (プロダクトゴール)**: tap/untap、履歴、README、Cakebrew 移行、Maintenance / Security は完了 ([status.md §プロダクト Should](status.md))
* **リリース**: GitHub [v1.2.0](https://github.com/stein2nd/s2j-cozy-brew/releases/tag/v1.2.0) + 配布 zip (`release:upload-github-asset`)
* **CI**: `swift-test` / `docs-lint` / `swift-quality` (`version:check` + `lint:swift`)

### 11.5. 品質評価 `{@spec:s11-5}`

* **コード品質**: ✅ 良好
  * Swift のモダンな機能 (async/await、@MainActor) を適切に使用
  * エラーハンドリングを実装
  * 型安全性を確保

* **アーキテクチャー**: ✅ 良好
  * モジュール分割が適切 (Core、Service、UI Components)
  * 依存関係が明確
  * 再利用性を考慮した設計

* **テスト**: ✅ 基盤は良好 (⚠️ カバレッジ、XCUITest の CI 組込みは Backlog)
  * `BrewServiceIntegrationTests`、UI コンポーネントテスト、ローカル `CozyBrewUITests` は実装済み
  * Codecov 連携は CI 実行。ゴールデン UI スナップショットは未採用

* **ドキュメント**: ✅ 良好
  * コードにコメントを記載
  * SPEC.md で仕様を明確化

---

## 12. Backlog `{@spec:s12}`

本章では、「今後の予定」を記載します。

**残りの未実装・部分実装の機能** (v1.2.0時点。Must / Should の完了状況は [status.md](status.md))。

### 12.1. 短期での改善予定 (1-3ヵ月) `{@spec:s12-1}`

#### 12.1.0. Issue `#21` / `#22` フォローアップ (オープン) `{@spec:s12-1-0}`

[#21](https://github.com/stein2nd/s2j-cozy-brew/issues/21) / [#22](https://github.com/stein2nd/s2j-cozy-brew/issues/22) は CozyBrew 側 P0– P5を完了済み。以下は close 時に切り出した **Maintenance 連携 UX** の拡張です。

**[#23 改善: Custom URL で Outdated / Warnings を開く (`open/outdated`, `open/warnings`)](https://github.com/stein2nd/s2j-cozy-brew/issues/23)**

* 現状: **`s2j-cozy-brew://open/security` のみ** (`MainWorkspaceShell.onOpenURL` → `cozyBrewNavigateToSecurity`)
* ゴール:
  * `s2j-cozy-brew://open/outdated` — Outdated (または Installed packages → Outdated) を選択・前面化
  * `s2j-cozy-brew://open/warnings` — Warnings (`cozyBrewNavigateToWarnings` 相当)
  * `open/security` と同型の URL パース、`SingleInstanceLaunchGuard` との組み合わせ
  * [maintenance-sharing-spec.md](maintenance-sharing-spec.md) の Custom URL 表を実装済みに更新
* 完了の目安: URL ハンドラのテスト1本以上、README / maintenance ミラーの URL 一覧更新
* 非目標: 件数を URL パラメータで渡す (正本は `maintenance-snapshot.json`)、CLI Manager 側の発火 UI (別 Issue 可)

**[#24 改善: brew user-state の outdated / doctor 確認済み UI (vulns と三軸 parity)](https://github.com/stein2nd/s2j-cozy-brew/issues/24)**

* 現状: **vulns** の「確認済みにする」(`acknowledgeBrewVulns`) のみ。`user-state.json` の **outdated / doctor** 軸に同等の明示 UI は未提供
* ゴール:
  * Outdated / Warnings で baseline を記録する UI (vulns と同レベルの明示操作)
  * `acknowledgments.brew.outdated` / `doctor` と対応 `fingerprints.*` を Store 正本に合わせて更新
  * [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) の対等 R/W を維持
* 完了の目安: 三軸の意味と vulns 実装との対照を `docs/` に追記、Store フィクスチャテスト、Outdated / Warnings のツールバーまたは一覧からの導線
* 非目標: Refresh 成功だけでの silent acknowledge、`npm` / `composer` の user-state (CLI Manager 主管)

#### 12.1.1. 外部パッケージ統合の完成 `{@spec:s12-1-1}`
* ✅ **S2J Source List 統合 (フェーズ1)** — `S2JSourceListAdapter`、`CozyBrewSourceListSidebar`、`MainWorkspaceShell` に `S2JSourceList.SidebarView` を載せる (フラット6セクション、Warnings オレンジバッジ、`s2j-source-list` v2.0.14以降)
* ✅ **S2J Source List (フェーズ2)** — `SourceItem.group` 階層 (Installed packages / Catalog)
* ✅ **`InstallFlowView` 配線 (Install)** + **Upgrade All** 確認 UI
* **残り (UI)**
  * Uninstall / 単体 Upgrade の確認フロー統一、ログストリームの共通化
  * 選択、アクセシビリティ、UI テストの拡充
  * brew 未導入 UX (`BrewNotAvailableView`) の手動での検証手順の整備 (→ [ux_flows_spec.md](ux_flows_spec.md) §3.4)

#### 12.1.2. ローカライズ (初期対応) `{@spec:s12-1-2}`
* ✅ en / ja `Localizable.strings` (`CozyBrewUIComponents/Resources`)
* ✅ 実行時の言語選択 (システム優先言語 + `CFBundleLocalizations`、§11.3.1)
* ✅ v1.2.0: Cask 単体アップグレードのオーバーレイ・失敗意訳・ターミナル委譲 UI (`CozyBrewL10n+UpgradeFailure`)
* **残り**: メニューバー英語直書き、`stringsdict`、`BrewNotAvailableView` 等、外部 SPM / 翻訳カバレッジ拡大

#### 12.1.3. CI/CD ワークフロー `{@spec:s12-1-3}`

§11.1.7: **完了**。残り: GitHub Release への **`.app` zip 自動アップロード**、notarize (手動 `release:upload-github-asset` は v1.2.0で運用開始)。

#### 12.1.4. テストカバレッジ向上 `{@spec:s12-1-4}`

* ✅ `BrewServiceIntegrationTests`、`UpgradeFailureMessagingTests`、`UISnapshotRenderTests` (基盤あり)
* **残り**: BrewManager のさらなる統合シナリオ、エッジケース、`CozyBrewUITests` の CI 組込み、カバレッジ閾値

### 12.2. 中期での改善予定 (3-6ヵ月) `{@spec:s12-2}`

#### 12.2.1. アクセシビリティ対応 `{@spec:s12-2-1}`
* VoiceOver 対応の詳細実装
* すべてのインタラクティブ要素に AccessibilityLabel を設定
* キーボードショートカットの実装
* コントラスト比の確認と改善

#### 12.2.2. パフォーマンス最適化 `{@spec:s12-2-2}`
* 大量パッケージ一覧の表示最適化 (仮想化)
* キャッシュ戦略の見直し
* 非同期処理の最適化

#### 12.2.3. エラーハンドリング強化 `{@spec:s12-2-3}`
* より詳細なエラーメッセージの実装
* エラーログの保存機能
* クラッシュレポートの統合 (opt-in)

#### 12.2.4. UI/UX 改善 `{@spec:s12-2-4}`

* ✅ インストール履歴 — `BrewOperationHistoryStore` + サイドバー History
* パッケージ検索のリアルタイム更新 (現状はクライアントフィルターで十分 — [status.md G3](status.md))
* 依存関係ツリーの可視化
* ダークモード対応の確認と調整

#### 12.2.5. Cakebrew からの移行機能 `{@spec:s12-2-5}`

* ✅ `CakebrewMigration` 検出シート + 履歴取り込み (Settings から再実行可)

### 12.3. 長期での改善予定 (6ヵ月以上) `{@spec:s12-3}`

下記の機能は、将来のエクステンションとして検討する項目です。

#### 12.3.1. 高度な機能 `{@spec:s12-3-1}`
* パッケージのバックアップ/リストア機能
* カスタム Tap の管理強化
* パッケージの依存関係の分析ツール
* バッチ操作 (複数パッケージの一括インストール/アンインストール)

#### 12.3.2. 統合機能 `{@spec:s12-3-2}`
* ターミナル統合 (brew コマンドの実行ログ表示)
* 通知機能 (アップデート通知、インストール完了通知)
* 統計情報の表示 (インストール済みパッケージ数、ディスク使用量など)

#### 12.3.3. プラットフォームエクステンション `{@spec:s12-3-3}`
* iPadOS 対応の検討
* iOS 対応の検討 (リモート管理など)

#### 12.3.4. コミュニティ機能 `{@spec:s12-3-4}`
* パッケージレビュー機能
* おすすめパッケージの表示
* コミュニティフィードバックの収集

---

## Appendix A: Xcode プロジェクト作成ウィザード推奨選択肢リスト `{@spec:s-appendix-a-xcode}`

* [COMMON_SPEC.md](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC.md) に準拠します。

**補足**:
* 本プロジェクトは Swift Package として他アプリケーションに組み込まれることを前提とします。そのため、Xcode ウィザードで「App」テンプレートを選ぶ必要はありません。
* 本リポジトリは **macOS 専用アプリケーション** (`CozyBrewApp`) + Swift Package ライブラリです。Appendix の iPadOS 記述は汎用テンプレート向け参考です。実際の最小 OS は **macOS v15.0** です。
* また、本リポジトリでは npm パッケージ [`@s2j/docs-linter`](https://github.com/stein2nd/docs-linter) を用い、ドキュメント品質 (表記揺れや用語統一) の検証を CI (`docs-lint.yml`) で実施します。
* **注意**: 実際のプロジェクトでは、XcodeGen (`project.yml`) を使用して Xcode プロジェクトを生成しています。このセクションは、手動で Xcode プロジェクトを作成する場合の参考情報です。

### 1. テンプレート選択 `{@spec:s1-2}`

* **Platform**: Multiplatform (macOS、iPadOS)
* **Template**: Framework または Swift Package

### 2. プロジェクト設定 `{@spec:s2-3}`

| 項目 | 推奨値 | 理由 |
| --- | --- | --- |
| Product Name | `s2j-cozy-brew` | `SPEC.md` のプロダクト名と一致 |
| Team | Apple ID に応じて設定 | コード署名のため |
| Organization Identifier | `com.s2j` | ドメイン逆引き規則、一貫性確保 |
| Interface | SwiftUI | SwiftUI ベースを前提 |
| Language | Swift (Swift v7.0) | Xcode v26.0.1に同梱される Swift バージョン (Objective-C は不要) |
| Use Core Data | Off | データ永続化不要 |
| Include Tests | On | `SPEC.md` にもとづきテストを考慮 |
| Include CloudKit | Off | 不要 |
| Include Document Group | Off | Document-based App ではない |
| Source Control | On (Git) | `SPEC.md` / GitHub 運用をリンクさせるため |

### 3. デプロイ設定 `{@spec:s3-7}`

| 項目 | 推奨値 | 理由 |
| --- | --- | --- |
| macOS Deployment Target | **macOS v15.0以上** | `s2j-about-window` v3 (Textual) および `project.yml` と一致 |
| iOS Deployment Target | (本アプリケーションは対象外) | macOS 専用。将来のマルチプラットフォーム化時に再定義 |

### 4. 実行確認の環境 (推奨) `{@spec:s4-6}`

| プラットフォーム | 実行確認ターゲット | 理由 |
| --- | --- | --- |
| macOS | **macOS v15.0以降** (推奨: 開発 Mac と同じ最新 macOS) | About / Acknowledgements / Formulae UI / brew 連携 |
| iPadOS | (本アプリケーションは対象外) | `scripts/test-local.sh` の iOS オプションは Package 検証用 |

### 5. CI ワークフロー補足 `{@spec:s5-2}`

**実装状況**: ✅ **完全実装** - Swift テスト、`docs-lint`、`swift-quality` (バージョン同期 + Swift lint) が実装済み

* 本プロジェクトでは、下記の GitHub Actions ワークフローを導入しています。
    * ✅ `swift-test.yml`: Swift Package のユニットテストの自動実行 (実装済み)
      * **`test-macos` ジョブ** (`runs-on: macos-latest`):
        * `actions/checkout@v5`、`maxim-lobanov/setup-xcode@v1` (`latest-stable`)
        * Swift Package テスト (`swift test --enable-code-coverage`)
        * Codecov へのアップロード (`codecov/codecov-action@v7`、`macos` フラグ)
      * **`build-release` ジョブ**:
        * `test-macos` ジョブの成功後に実行
        * リリース・ビルド (`swift build -c release`)
        * ビルド成果物のアップロード (`actions/upload-artifact@v6`)
    * ✅ `docs-lint.yml`: Markdown ドキュメントの表記揺れ検出 (Docs Linter) (実装済み)
      * **`lint-docs` ジョブ** (`runs-on: ubuntu-24.04`):
        * `actions/checkout@v5`、Node.js v24 (`actions/setup-node@v5`)
        * `npm ci` と `npm run lint:docs`
        * 対象: `README.md`、`CHANGELOG.md`、`docs/**/*.md`
    * ✅ `swift-quality.yml`: バージョン同期と Swift 品質 (実装済み)
      * **`version-check` ジョブ** (`runs-on: ubuntu-24.04`): Node.js v24、`npm run version:check`
      * **`lint-swift` ジョブ** (`runs-on: macos-latest`): Setup Xcode → IndexStore 用 `DYLD_LIBRARY_PATH` → Homebrew (xcodegen / SwiftLint / SwiftFormat) + Periphery Release **3.8.0** → `npm run lint:swift` (詳細は §11.1.7)
* **ローカルテストスクリプト**:
  * ✅ `scripts/test-local.sh`: コミット前に CI/CD と同じテストを実行して問題を早期発見
    * macOS/iPadOS 対応の汎用スクリプト
    * Swift Package テスト、Xcode プロジェクト生成とテスト、iOS/iPadOS テストを統合
    * Package.swift から自動でデフォルト値の検出機能を実装
    * 優先順位: 1. コマンドライン引数 (npm スクリプトからの引数含む) > 2. 自動検出 (Package.swift から) > 3. 環境変数 > 4. デフォルト値
    * 環境変数によるカスタマイズ対応 (`SCHEME_NAME`、`ENABLE_XCODE_PROJECT`、`XCODEGEN_AUTO_INSTALL` など)
    * **利用例**:
      ```zsh
      # 基本的な使用方法 (Package.swift から自動検出)
      ./scripts/test-local.sh

      # npm スクリプトから引数を渡す場合
      npm run test:local -- --skip-ios
      npm run test:local -- --scheme-name MyApp --ios-device "iPhone 15"

      # 環境変数でカスタマイズする場合
      SCHEME_NAME=MyApp IOS_DEVICE="iPhone 15" ./scripts/test-local.sh

      # コマンドライン引数で直接指定する場合
      ./scripts/test-local.sh --scheme-name MyApp --ios-device "iPhone 15" --skip-ios
      ```
* macOS Runner では `swift test --enable-code-coverage` を実行し、テスト・カバレッジを出力します
* 本プロジェクトは macOS 専用のため、iPadOS 互換性テストは対象外です

## Appendix B: 開発上の留意点 (短文まとめ) `{@spec:s-appendix-b}`

* `brew` コマンドの出力は `--json=v2` を活用してパース安定化を図ります。
* Apple Silicon と Intel の brew パス差に注意し、必ず検出ロジックを入れます。
* 自動実行系 (インストール/アップグレード) は必ずユーザーの明示許可を得る設計にします。
* ユーザーに対するエラーメッセージは "friendly" に書き換えつつ、"詳細ログ表示" を併設します。
