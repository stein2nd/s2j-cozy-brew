# S2J CozyBrew — Brew CLI 連携仕様

本ドキュメントでは、Homebrew (brew) との連携に関する仕様を定義します。BrewCore (CozyBrewCore) モジュールの責務と API を明文化します。

---

## 1. 概要 `{@brew_integration_spec:s1}`

* brew の内部実装は再作成しません。CLI をラップします。
* 実行は `/usr/bin/env brew ...` 形式で、環境 PATH を尊重します。
* 非同期実行 (`async/await`) を標準とします。
* **非対話**: すべての brew 実行で `HOMEBREW_NO_ASK=1` / `NONINTERACTIVE=1` を付与します。`install` / `upgrade` には `--yes` を付け、依存 Formula も含めたアップグレード確認 (`Do you want to proceed…`) でブロックしないようにします。

---

## 2. BrewBinaryLocator (バイナリ検出) `{@brew_integration_spec:s2}`

### 2.1. 検出パス `{@brew_integration_spec:s2-1}`

| アーキテクチャー | 優先パス | フォールバック |
| --- | --- | --- |
| Apple Silicon | `/opt/homebrew/bin/brew` | `which brew` |
| Intel | `/usr/local/bin/brew` | `which brew` |

### 2.2. 検出ロジック `{@brew_integration_spec:s2-2}`

1. 実行環境 (Apple Silicon / Intel) を判定します。
2. 上記の優先パスが存在するか確認します。
3. 存在しない場合、`/usr/bin/which brew` の結果を使用します。
4. いずれも見つからない場合は「brew 未導入」と判定します。

### 2.3. 環境 PATH の補正 `{@brew_integration_spec:s2-3}`

* `HOMEBREW_PREFIX` 等の環境変数を把握し、brew 実行時に適切な PATH が通るようにします。
* Apple Silicon / Intel に応じた PATH 設定を検証します。

---

## 3. BrewProcess (プロセス実行ラッパー) `{@brew_integration_spec:s3}`

### 3.1. API 設計 `{@brew_integration_spec:s3-1}`

```swift
public struct BrewResult {
    public let stdout: String
    public let stderr: String
    public let code: Int32
}

public final class BrewProcess {
    public static func run(_ args: [String], environment: [String:String]? = nil) async throws -> BrewResult
}
```

### 3.2. 実行方式 `{@brew_integration_spec:s3-2}`

* 実行体: `/usr/bin/env`
* 引数: `["brew"] + args`
* 標準出力・標準エラーを Pipe で分離し、終了後に文字列として取得します。

### 3.3. 実行例 (概念) `{@brew_integration_spec:s3-3}`

```swift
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
```

### 3.4. エンコーディング `{@brew_integration_spec:s3-4}`

* 出力は UTF-8で解釈します。
* 解釈に失敗した部分は適宜フォールバックします。

### 3.5. リアルタイム・ログ `{@brew_integration_spec:s3-5}`

* 標準入出力をストリームに流す設計とし、インストール進捗等でリアルタイム表示に対応します。
* `InstallProgressView` 等でログを逐次表示できるようにします。

---

## 4. BrewInstaller (Homebrew インストール補助) `{@brew_integration_spec:s4}`

### 4.1. 目的 `{@brew_integration_spec:s4-1}`

brew 未導入ユーザーに対して、公式インストール・スクリプトの実行を補助します。

### 4.2. 公式インストール・スクリプト `{@brew_integration_spec:s4-2}`

```
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

* ダウンロード先 URL は固定し、ユーザーに提示します。
* 実行は **ユーザーの明示的承諾** を必須とします (opt-in)。

### 4.3. 責務 `{@brew_integration_spec:s4-3}`

* ユーザー許諾確認
* ログのリアルタイム表示
* 失敗時の対処説明
* 導入スクリプト実行ロジック (ユーザー承認の UI フローが前提)

### 4.4. 設計上の注意 `{@brew_integration_spec:s4-4}`

* 自動導入は opt-in、ユーザー承諾必須です。
* 強制的な sudo は避けます。
* スクリプト実行は標準出力で行い、エラーをリアルタイム表示します。
* 失敗時のログ保存を行います。
* インストール中は明確な進捗とロールバック手順を表示します。

---

## 5. パッケージ詳細 (`brew info`) `{@brew_integration_spec:s5}`

* 詳細画面の表示時に `brew info --json=v2 <name>` を実行します (Cask は `--cask` を付与)。
* 併せてプレーン `brew info <name>` を実行し、**Installed Versions / Options / Analytics** など JSON にない行を `BrewInfoTextParser` で補完します。
* `installed[].runtime_dependencies` から **Recursive Runtime** 行を組み立て、インストール済み一覧と照合して ✔ 表示します。
* 一覧、Outdated 由来の `Package` (インストール状態・`installed_versions` 等) とマージし、**説明 (`desc`)**・**homepage**・**dependencies** を補完します。
* 取得失敗時は一覧データのみ表示し、警告メッセージを出します。

---

## 6. brew services 連携 `{@brew_integration_spec:s6}`

### 5.1. 一覧の照合 `{@brew_integration_spec:s5-1}`

* 起動時に `brew services list --json` を実行し、`Name` を Formula 名として保持します。
* Installed / Outdated / Formulae 一覧では、`brew services` に登録がある Formula を **上位に表示** します (`started` > `error` > その他)。
* Installed / Formulae / Casks 表示時は `brew outdated` と照合し、該当行に Update Available / [Upgrade] を付与します。
* 行バッジ `Service · {status}` で状態を示します。

### 5.2. アップグレード `{@brew_integration_spec:s5-2}`

* `brew services` に登録され、状態が `started` または `error` の Formula を Upgrade する場合:
  1. `brew services stop <name>`
  2. `brew upgrade <name>`
  3. `brew upgrade` 成功後に `brew services start <name>` (再起動)
* Upgrade 失敗時は、可能なら `brew services start` でサービスを復旧します。
* Cask は `brew services` の対象外のため、従来どおり `brew upgrade --cask` のみです。

### 5.3. Cask と管理者パスワード `{@brew_integration_spec:s5-3}`

* `/Applications` への配置などで Homebrew が `sudo` を使う Cask では、Upgrade 中に **macOS 標準の管理者パスワードダイアログ** が出ることがあります (CozyBrew 側では `NONINTERACTIVE` / `--yes` でも抑止できません)。
* UI は Cask Upgrade 中に「パスワードを求められることがある」旨を **右上の進行カード** で案内します (全画面の暗幕オーバーレイは使わず、管理者ダイアログが前面に来やすくする)。
* ダイアログをキャンセルした / CLI が失敗した (`sudo` / TTY 不足 / App Management など) 場合は、意訳メッセージと生ログを表示します。
* 失敗ログが Cask の **ターミナル委譲** 条件に該当するとき、**失敗した行の直下** (一覧) または操作欄の下 (詳細) に `PackageUpgradeFailurePanel` を出します。長い意訳・ログは DisclosureGroup「Show details」、ターミナル UI は `BrewUpgradeTerminalFallbackView` が担います:
  * **Copy Command** — `BrewBinaryLocator` と同じ絶対パスの `brew upgrade --yes --cask <token>` をクリップボードに (先頭に `sudo brew` は付けない。Homebrew が必要箇所で `sudo` を呼ぶ)。
  * **Run in Terminal** — 上記をコピーした後、Apple Events 経由で Terminal を起動し `do script` で実行 (`BrewTerminalLauncher`)。初回は Automation (CozyBrew → Terminal) と `Info.plist` の `NSAppleEventsUsageDescription` が必要。
  * **App Management…** — 既存の `x-apple.systempreferences:` リンク (`BrewUserMessage.appManagementSettingsURL`)。
* 判定は `BrewCaskTerminalFallback.suggestsTerminalFallback(stderr:packageType:)` (Cask かつ `sudo` / `terminal is required` 等)。
* **「アプリケーションの変更が阻止されました」** (App Management): Cask が他アプリケーションを更新する際、macOS が CozyBrew を拒否することがあります。**システム設定 → プライバシーとセキュリティ → アプリケーションの管理** で CozyBrew をオンにし、再度 Upgrade するか、ターミナル委譲を使います。
* ターミナルで Upgrade したあと GUI の Outdated を合わせるには、ツールバー **Refresh** → `BrewManager.refreshApplicationState()` (§5.4)。

### 5.4. ツールバー Refresh (一覧の再同期)`{@brew_integration_spec:s5-4}` `{@brew_integration_spec:s5-4}`

右上 `arrow.clockwise` (ラベル **Refresh**) の動作は **選択中のサイドバー** により分岐します (`MainWorkspaceShell` ツールバー)。

| サイドバー | 呼び出し | 備考 |
| --- | --- | --- |
| **Warnings** | `refreshDoctorWarnings()` | `brew doctor` 再実行。brew 未検出時は無効 |
| **Environment** | `BrewEnvironmentDetailView` 再取得 (`fetchEnvironmentSnapshot`) | HTTP/brew 一覧とは無関係。ツールバーは `environmentRefreshGeneration` をインクリメント |
| **Security** | `refreshSecuritySnapshot()` | `brew vulns` 専用 ([brew-vulns-spec.md](brew-vulns-spec.md))。`refreshApplicationState` からは切り離す |
| **Formulae** | `refreshCatalogFormulae()` | formulae.brew.sh HTTP のみ。**`brew update` は行わない** |
| **Casks** | `refreshCatalogCasks()` | 同上 (Cask JSON) |
| **上記以外** (Installed / Outdated / Taps 等) | `refreshApplicationState()` | 下記手順 |

`refreshApplicationState()` の手順: `["update"]` (`brew update`) → `refreshInstalledPackages(managingLoading: false)` → `refreshOutdatedPackages(managingLoading: false)` → `refreshTaps(managingLoading: false)` → `refreshManagedServices()`。外側で `isLoading` を1回だけ立て、一覧に `ProgressView` を出します。

* `update()` 単体は **brew の式更新のみ** (一覧は再取得しない)。ツールバーからは呼びません。
* ターミナル委譲で Cask を上げた後、Outdated から消えない場合の **想定操作** は Installed packages 系での **Refresh** (`refreshApplicationState`) です。Formulae / Casks カタログの再取得には使いません ([§9](brew_integration_spec.md))。

---

## 7. 権限・実行コンテキスト `{@brew_integration_spec:s7}`

* brew の実行ユーザー権限を把握します。
* 環境変数 (`HOMEBREW_PREFIX` 等) を把握します。
* brew 自体は通常ユーザー権限で動作し、sudo を要求しない設計を目指します (brew は通常 sudo を要求しません)。

---

## 8. `brew doctor` (Warnings タブ) `{@brew_integration_spec:s8}`

* コマンド: `["doctor"]` (JSON API なし、プレーンテキストのみ)。
* **stdout と stderr を結合** して `BrewDoctorParser` に渡します (Warning 本文は stderr に出ることが多い)。
* **終了コード1** でも Warning がパースできれば成功扱いとし、`doctorErrorMessage` は立てません。
* Disclaimer 行は `preamble`、各 `Warning:` ブロックは `BrewDoctorWarning` (`title` / `bodyLines` / 先頭インデント行の `items`) に分割します。
* 空出力かつ非ゼロ終了のみを実行失敗とみなします。

---

## 9. Formulae / Casks カタログタブ `{@brew_integration_spec:s9}`

* **Formulae** / **Casks** タブは [formulae.brew.sh](https://formulae.brew.sh/) の JSON API から取得します (`/api/formula.json` / `/api/cask.json`)。Web ページの HTML ではなく API を使用します。**Homebrew CLI (`brew update` 等) は不要** です。
* 応答を `Formula` / `Cask` としてデコードし `Package` 化。ローカル `brew list` と名前照合してインストール状態を上書きします。
* 一覧は **名前順**。UI では先頭文字の **7ページ** (`A–E` … `6–0`) に分割し、検索なしの場合は1ページ分のみ表示する (全件を1つの `List` に載せない)。ページバー (`CatalogPageRangeBar` / `WorkspaceSharedUI`) は `LazyVGrid` で折り返し、読み込み後 **各タブに件数** を付けて表示する (例: `A – E (1234)`)。件数は `BrewManager.catalogFormulaeCount(for:)` / `catalogCasksCount(for:)`。
* **サイドバー Formulae / Casks バッジ:** 上記ページ件数の **合計** と一致 (`BrewManager+CatalogBadge`)。10,000件超は `SourceListCountBadgeFormat` でコンパクト表示 (`7,871` は通常表記のまま)。
* 生 JSON を6時間キャッシュ (`BrewCache`)。`refreshCatalogFormulae()` / `refreshCatalogCasks()` は **有効なキャッシュを先に適用** してからネットワーク取得し、成功時に上書きします。decode はバックグラウンド、`catalog*Generation` で UI に再構築を通知します (巨大配列を `@Published` で渡さない)。
* **取得タイミング**
  * サイドバーで Formulae / Casks を選んだとき: `BrewWorkspaceDetail` の `onChange(selectedSidebarItem)` → `BrewWorkspaceProvider.onSelect` で該当 `refreshCatalog*` を起動 (`PackageListView` 側の `.task` と併用)。
  * 一覧 (`PackageListView`) 表示中、カタログが空 (`hasCatalogFormulae` / `hasCatalogCasks` が false) のとき: `.task(id: selectedSidebarItem)` で初回取得を補完。
  * ツールバー **Refresh**: §5.4のとおりカタログ専用 `refreshCatalog*` (読み込み中は `catalogFormulaeIsLoading` / `catalogCasksIsLoading` でボタン無効)。
* 初回取得中かつカタログ未読み込みのときのみ一覧にスピナー。ネットワーク失敗でキャッシュもない場合は `catalogFormulaeErrorMessage` / `catalogCasksErrorMessage` を表示します (キャッシュ表示済みの再取得失敗ではエラーを上書きしない)。
* HTTP は `BrewFormulaeAPIClient` が `URLSession` で取得します。**`User-Agent` を明示** (`cozyBrewUserAgent()`)。`URLSessionConfiguration.waitsForConnectivity` は **`false`** (オフライン時に `data(from:)` が長期ブロックされ、一覧がスピナーのまま止まるのを避ける)。タイムアウト: リクエストは120秒、リソースは300秒。
* `Info.plist` の `CFBundleShortVersionString` / `CFBundleVersion` は **文字列型** とし、CFNetwork がバージョンを文字列として読めるようにします ([security_spec.md §6](security_spec.md))。

---

## 10. 利用例 (コマンド) `{@brew_integration_spec:s10}`

| 用途 | 引数例 |
| --- | --- |
| 環境診断 (Warnings) | `["doctor"]` |
| Formulae カタログ (HTTP) | `https://formulae.brew.sh/api/formula.json` |
| Casks カタログ (HTTP) | `https://formulae.brew.sh/api/cask.json` |
| インストール済み一覧 | `["list", "--formula"]` / `["list", "--cask"]` |
| パッケージ情報 | `["info", "--json=v2", name]` |
| インストール | `["install", "--yes", name]` |
| アンインストール | `["uninstall", name]` |
| アップグレード | `["upgrade", "--yes", name]` または `["upgrade", "--yes"]` |
| リポジトリ更新 | `["update"]` |
| 検索 | `["search", query]` |
| Tap 一覧 | `["tap"]` / `["tap", "--json"]` |
| Tap 追加 | `["tap", "user/repo"]` |
| Tap 削除 | `["untap", name]` |

* 詳細は [models_spec.md](models_spec.md) の JSON 形式と合わせて参照してください。
* GUI: [ux_flows_spec.md §3.0](ux_flows_spec.md#30-現行実装-2026-11-22-時点) (公式 Tap の untap は拒否。untap 前に `brew tap-info --json` で Formula/Cask 件数とインストール済み名を確認ダイアログに表示)。

---

## 11. 設定の表示 (GUI 方針) `{@brew_integration_spec:s11}`

* **正本:** ユーザーの Homebrew 設定は **`brew config`** および環境変数 (`HOMEBREW_*`)。Cozy Brew はこれを **上書きしない** (GUI からの `brew config set` はフェーズ1では行わない)。
* **取得 (実装済み):** `BrewEnvironmentFetcher` (`BrewProcess` 経由、非同期) — `brew config`、`brew --version`、`brew --prefix` 等。`BrewManager.fetchEnvironmentSnapshot` から UI が利用。
* **表示:** [ux_flows_spec.md §6.2](ux_flows_spec.md) の **Homebrew 環境** — メイン **Environment** サイドバー (`BrewEnvironmentDetailView`)。`brew doctor` は **Warnings** サイドバー ([§10 表](brew_integration_spec.md) の `doctor`)。
* **ユーザー操作:** 全文コピー、Finder でパスを開く、ターミナルで編集用コマンドを開く。変更手順は Homebrew 公式ドキュメントにリンクしてよい。
* **テスト:** 実 `brew` に依存しないユニットテストは、固定文字列のパースまたはモック stdout を用いる (CI ゲート)。

---

## 12. 関連仕様 `{@brew_integration_spec:s12}`

| トピック | ドキュメント |
| --- | --- |
| `brew vulns`、Security UI | [brew-vulns-spec.md](brew-vulns-spec.md) |
| スナップショット共有・他アプリケーション連携 | [maintenance-sharing-spec.md](maintenance-sharing-spec.md) |
