# S2J CozyBrew — Issue `#22`: インストール済み Formula の脆弱性 (`brew vulns`)

> **状態:** **確定** (正本 `docs/`)。GitHub [#22](https://github.com/stein2nd/s2j-cozy-brew/issues/22)。  
> **表記:** 製品名 **CozyBrew** ([docs_mod 用語・実装順](../docs_mod/README.md))。  
> **関連:** [#21 他アプリケーション連携](maintenance-sharing-spec.md) — 件数、`delta`、fingerprint は **`slices.brew.*`** 経由で公開 (`MaintenanceSnapshotMerger` / `@_spi(S2JFriend)`)。

---

## 1. 目的と非目標 `{@brew-vulns-spec:s1}`

### 1.1. 目的 `{@brew-vulns-spec:s1-1}`

* インストール済み **Formula** に対する既知の脆弱性を、Homebrew 公式の **`brew vulns --json`** を正本として取得・表示する。
* **`brew doctor` (環境 Warnings) と UI、用語、件数を混同しない**。
* スキャンは **重い・ネットワーク必須** のため、`refreshApplicationState()` から **切り離し**、完了まで **前回結果** を表示する。
* [#21](maintenance-sharing-spec.md) の **`slices.brew`** に vulns 軸を載せ、[S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) が **Public decode のみ** で Homebrew 行を表示できる (brew スライスの merge は CozyBrew のみ)。

### 1.2. 非目標 (v1) `{@brew-vulns-spec:s1-2}`

* **Cask** の脆弱性スキャン (`brew vulns` 公式ヘルプ: Cask は非対象)。
* `brew audit` を CVE 監査としての利用。
* [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) 側での `brew vulns` 独自実行 (canonical は CozyBrew)。
* npm / Composer audit との **合算バッジ**。

---

## 2. 用語対照 (Warnings ≠ Security) `{@brew-vulns-spec:s2}`

| ユーザー向けラベル | brew コマンド | 意味 | 現行 UI |
| --- | --- | --- | --- |
| **Warnings** | `brew doctor` | 環境・設定の診断メッセージ | サイドバー最上位、オレンジバッジ |
| **Security** / **Vulnerabilities** | `brew vulns` | OSV.dev ベースの **CVE/GHSA** | **新規** (doctor バッジを流用しない) |
| Outdated | `brew outdated` | 新バージョンあり | 既存 |
|  (補助、v1非必須) | `brew outdated --vulnerable` | Outdated **かつ** 脆弱性あり | 本 Issue の主指標にしない |

`brew audit` は Formula **メンテナー向けスタイル監査** であり、本機能と **無関係** とします。

---

## 3. 件数定義 (固定) `{@brew-vulns-spec:s3}`

**UI、`BrewManager`、`slices.brew` (merge 後 JSON)、[S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) decode は、同一定義のみを使います。** 集計は **`BrewVulnsSummary.make(from:)`** の **単一関数** から導出します。

| 名称 | 定義 | スナップショット上のパス (例) |
| --- | --- | --- |
| `vulnerableFormulaCount` | `findings` のうち、未パッチの `vulnerabilities` が **1件以上** ある **formula 数** (`patched` のみの行は数えない) | `slices.brew.counts.vulnerableFormulaCount` |
| `openVulnerabilityCount` | 上記 formula に属する **オープン** vulnerability エントリの **合計** | `slices.brew.counts.openVulnerabilityCount` |
| `checkedFormulaCount` | brew vulns JSON の `checked` (UI メタ。スナップショット必須ではない) | — |
| `complete.vulnsScan` | brew vulns JSON の `complete == true` | `slices.brew.complete.vulnsScan` |
| `delta.vulnerableFormulaeAdded` / `Removed` | 前回 **成功した vulns スキャン** の vulnerable formula **名前集合** の差分 | `slices.brew.delta.*` |

※ `openVulnerabilityCount` ≥ `vulnerableFormulaCount` になりうる (1 `formula` に複数 CVE)。

### 3.2. brew CLI `complete` → スナップショット `{@brew-vulns-spec:s3-2}`

| brew `brew vulns --json` | `MaintenanceSnapshot` (`slices.brew`) |
| --- | --- |
| `complete` (boolean) | `complete.vulnsScan` |
|  (UI カバレッジ) | `counts` / `freshness.vulnsAt` は [§6](brew-vulns-spec.md) merge で更新 |
| `capabilities.vulnsCommand` | Homebrew が vulns コマンド対応か (§4.4)。brew JSON の `complete` とは別 |

### 3.3. `patched` の扱い `{@brew-vulns-spec:s3-3}`

`findings[].patched` / `findings[].vulnerabilities` の関係は **Homebrew の JSON 正本** に従い、パーサー内で「オープン」とみなす条件をテストで固定します。  
`--no-ignore-patches` は、v1では **付けません** (デフォルトの Homebrew 動作)。

---

## 4. Homebrew CLI 連携 `{@brew-vulns-spec:s4}`

### 4.1. コマンド `{@brew-vulns-spec:s4-1}`

実行は、既存 **`BrewProcess.run`** 経由とします (`HOMEBREW_NO_ASK=1` / `NONINTERACTIVE=1` 維持)。stderr に API ダウンロードログが出る場合があるが、**正本は stdout の JSON** とします。

| 項目 | 値 |
| --- | --- |
| 基本 | `brew vulns --json` |
| 引数なし | インストール済み **Formula** 全体 (Cask、他 PM はスキャン外) |
| 将来拡張 | `--severity`、`--fix-available` 等 (設定または上級者向け) |

### 4.2. JSON トップレベル (観測ベース) `{@brew-vulns-spec:s4-2}`

| フィールド | 型 | 備考 |
| --- | --- | --- |
| `findings` | array | 脆弱性あり得る formula 行 |
| `skipped_formulae` | string[] | スキップ理由は、別途ヘルプ参照 |
| `checked` | number | チェック試行数 |
| `complete` | boolean | `false` でも findings は有効な場合あり |
| `unscanned_formulae` | object | 未スキャン式 |
| `outdated_without_sbom` | array | カバレッジ注意 |

### 4.3. `findings[]` 要素 (観測ベース) `{@brew-vulns-spec:s4-3}`

| フィールド | 用途 |
| --- | --- |
| `formula`, `version`, `tag`, `repo_url` | 一覧行、詳細ヘッダー |
| `vulnerabilities[]` | `id`, `severity`, `summary`, `aliases`, `fixed_versions` |
| `patched` | パッチ適用済み ID 等 |

### 4.4. 機能ゲート (capabilities) `{@brew-vulns-spec:s4-4}`

起動時または初回 vulns 試行前に `brew vulns -h` の成否、または既知の brew バージョン表で判定します。

| 状態 | 挙動 |
| --- | --- |
| 非対応 brew | `refreshSecuritySnapshot()` はスキップ。UI に「要 Homebrew 更新」、`slices.brew.capabilities.vulnsCommand: false` を merge |
| 対応 brew | 通常フロー。`slices.brew.capabilities.vulnsCommand: true` |

---

## 5. ドメインモデルとパーサー `{@brew-vulns-spec:s5}`

### 5.1. 配置 `{@brew-vulns-spec:s5-1}`

将来 [#21](maintenance-sharing-spec.md) の **`S2JMaintenanceStore`** (`@_spi(S2JFriend)`) に `BrewVulnsSummary` と fingerprint 算出を移す場合も、**シグネチャを変えません**。

| コンポーネント | モジュール (案) |
| --- | --- |
| `BrewVulnFinding`、`BrewVulnerability`、`BrewVulnsScanResult` | `CozyBrewCore` |
| `BrewVulnsParser` | `CozyBrewCore` (`BrewDoctorParser` と同階層) |
| `BrewVulnsSummary.make(from:)` | 同上 (件数、fingerprint 入力) |
| `refreshSecuritySnapshot()` オーケストレーション | `CozyBrewService` / `BrewManager` |

### 5.2. パース失敗 `{@brew-vulns-spec:s5-2}`

* stdout が空 / JSON 不正 → **前回成功キャッシュ** を保持し、`securityErrorMessage` をセット。
* 終了コードが非ゼロでも **有効 JSON が stdout にあれば、** doctor と同様に成功扱いを検討 (実機ログで確定)。

### 5.3. キャッシュ `{@brew-vulns-spec:s5-3}`

* キー例: `BrewCacheKey.securityVulns` (生 JSON または `BrewVulnsScanResult` の Codable)。
* `complete == false` でもキャッシュは保存し、UI で「一部のみスキャン」を明示。

---

## 6. `refreshSecuritySnapshot()` ライフサイクル `{@brew-vulns-spec:s6}`

`refreshDoctorWarnings()` / `refreshApplicationState()` と **並列の別 API** とします。

```mermaid
sequenceDiagram
  participant UI
  participant BM as BrewManager
  participant BP as BrewProcess
  participant M as MaintenanceSnapshotMerger

  UI->>BM: refreshSecuritySnapshot()
  BM->>BM: securityIsLoading = true
  BM->>BP: vulns --json
  BP-->>BM: JSON
  BM->>BM: BrewVulnsParser + BrewVulnsSummary
  BM->>BM: delta vs previous vulns axis
  BM->>M: merge(slice: brew, axis: vulns)
  BM->>BM: securityIsLoading = false
```

| 項目 | 仕様 |
| --- | --- |
| 実装段階 | **P1:** `BrewVulnsSummary` + Merger (vulns null 可)。**P2:** Security UI。**P1終了時** に UI 表示件数 = Summary = merge 後 `slices.brew.counts` の Golden (§9) |
| `refreshApplicationState()` | **vulns を呼ばない** (Outdated Refresh をブロックしない) |
| 起動時 | v1: **自動フルスキャンはしない** (コスト)。キャッシュ or 未取得表示。ユーザー操作でスキャン |
| Security タブ選択時 | 未取得なら **初回スキャンを促す** (doctor タブと同型でも可) |
| ツールバー Refresh | **Security タブ** では `refreshSecuritySnapshot()` のみ |
| 日次メンテナンス | v1では **Security 画面の Refresh + 将来メニュー統合** を想定 (専用日次 UI がない間は doctor / outdated と並ぶ **メンテナンス操作の第3ボタン** として定義) |

Published 状態 (案):

* `securityFindings: [BrewVulnFinding]` (または formula 行ビューモデル)
* `securityIsLoading`、`securityErrorMessage`
* `securityScanMeta` (`complete`、`checked`、`skippedFormulae` 件数)
* `vulnerableFormulaCount`、`openVulnerabilityCount` (computed または `BrewVulnsSummary`)

---

## 7. UI / UX `{@brew-vulns-spec:s7}`

### 7.1. サイドバー `{@brew-vulns-spec:s7-1}`

`S2JSourceListAdapter.syncSidebarBadges` に **Security 用 ID** を追加 (Warnings は従来どおり `customRowContent`)。

* **新規トップレベル** `Security` (表示名は Localizable で **Vulnerabilities** も可)。`Warnings` の **兄弟**。
* バッジ (`customRowContent`):
  * **赤 + 件数**: `vulnerableFormulaCount > 0` (色だけに頼らず数字を常に表示)
  * **緑 + `0`**: **直近の `refreshSecuritySnapshot()` が成功** かつ `vulnerableFormulaCount == 0` のときのみ (未スキャン・失敗・キャッシュのみ復元では出さない)
  * **非表示**: 上記以外 (「安心」と誤解させない)
  * VoiceOver: 件数あり / 既知なし / 未確定の `accessibilityLabel` (画面バッジに Danger/Safe 文言は出さない)
* **Warnings バッジ (doctor 件数) を vulns に流用しない**。

### 7.2. Security 画面 `{@brew-vulns-spec:s7-2}`

* Formula 行一覧 (深刻度、summary 抜粋、Fixed in)。
* 行タップ → 詳細 (CVE ID、aliases、`fixed_versions`、formula `repo_url`)。
* フッターまたはバナー: **Cask はスキャン対象外**、`complete == false` の注意、`skipped_formulae` 件数リンク (将来 `--list-skipped` 連携は v1.1)。
* Upgrade 導線: formula 名から既存 **Upgrade / Outdated** に遷移可 (v1はナビゲーションのみ、自動 upgrade なし)。

### 7.3. Custom URL (`#21` と共有) `{@brew-vulns-spec:s7-3}`

* 例: `s2j-cozy-brew://open/security` (URL スキーム **仮**) — [maintenance-sharing-spec.md §1.1](maintenance-sharing-spec.md) 命名表に準拠

---

## 8. `brew outdated --vulnerable` (v1では採用しない) `{@brew-vulns-spec:s8}`

Outdated 行への補助バッジとしては **将来検討** とします。本 Issue の canonical は **`brew vulns` のみ** とします。
採用する場合は `slices.brew` 上で別フィールド名 (例: `outdatedAndVulnerableCount`) とし、`vulnerableFormulaCount` と **混同しません**。

---

## 9. テスト `{@brew-vulns-spec:s9}`

| 種別 | 内容 |
| --- | --- |
| フィクスチャ | `Tests/Fixtures/brew-vulns-*.json` — empty / single CVE / patched / `complete: false` / multi-CVE |
| パーサー | `BrewVulnsSummary` → `vulnerableFormulaCount` / `openVulnerabilityCount` の Golden |
| ストア | merge 後 `slices.brew.counts` が Summary と **一致** (Merger 統合テスト、P1) |
| ゲート | `brew vulns` 非依存 (CI はフィクスチャのみ) |

---

## 10. Acceptance Criteria (追跡用) `{@brew-vulns-spec:s10}`

Issue `#22` のチェックリストと対応:

| 区分 | 本ドラフトでの固定 |
| --- | --- |
| ドキュメント | 本ファイル + [maintenance-sharing-spec.md](maintenance-sharing-spec.md)。[brew_integration_spec.md](brew_integration_spec.md) と併読 |
| 実装 | §5–§7 |
| `#21` 連携 | [maintenance-sharing-spec.md §4–5](maintenance-sharing-spec.md) |
| 非目標 | §1.2 |

---

## 11. 参照 `{@brew-vulns-spec:s11}`

* 現行 doctor 実装: `BrewDoctorParser`、`BrewManager.refreshDoctorWarnings()`
* 現行 Refresh (Security タブ): `BrewManager.refreshSecuritySnapshot()` — [brew_integration_spec.md §5.4](brew_integration_spec.md)
* 共有契約: [maintenance-sharing-spec.md](maintenance-sharing-spec.md)
