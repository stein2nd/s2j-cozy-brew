# S2J CozyBrew — Issue `#21`: メンテナンス状態の共有 (`#22` vulns 軸を含む契約)

> **状態:** **確定**。契約・型・merge の **正本** は [s2j-maintenance-store `docs/maintenance-sharing-spec.md`](https://github.com/stein2nd/s2j-maintenance-store/blob/main/docs/maintenance-sharing-spec.md) (本ファイルは **ミラー**、リンク互換用)。GitHub [#21](https://github.com/stein2nd/s2j-cozy-brew/issues/21)。  
> **関連:** [#22 `brew vulns`](brew-vulns-spec.md) — `slices.brew` に **初版から vulns フィールドを予約** し、手戻りを避ける。  
> **表記:** 製品名は本文 **CozyBrew** (タイトルの S2J CozyBrew と同義)。用語・実装順は [docs_mod/README.md](../docs_mod/README.md)。

### 方針確定 (#21) `{@maintenance-sharing-spec:s-h001}`

* **同一 Mac 上の S2J アプリケーション間で共有する「メンテナンス状態」の正本** は **App Group コンテナ** とする (状態マシンの実体 = コンテナ内 JSON の読み書き・バージョン遷移)。
* 共有基盤の概念名・共有 SPM は **S2J Maintenance Store** (`S2JMaintenanceStore`) とする (§1.1)。
* `maintenance-snapshot.json` は **スライス単位の主管** (`brew` / `npm` / `composer`) を持ち、friend アプリケーションは **自分のスライスのみ** merge して書く。権限上は friend 同士 **対等**、操作の正本は **系ごとに分離** (§1.2、§5)。
* 本文の **App Group ID、URL スキーム、一部型名** は引き続き調整余地あり。確定表は §1.1。

---

## 1. 原則 `{@maintenance-sharing-spec:s1}`

| 原則 | 内容 |
| --- | --- |
| **正本 (系別)** | **`brew`** 鮮度・操作は **CozyBrew**。**`npm` / `composer`** 鮮度は [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) 駆動の Adapter が主管。Homebrew の **`brew` 実行** は CozyBrew のみ ([S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) は誘導) |
| **canonical** | 件数、「新規発生」は friend が書いた **`maintenance-snapshot.json`** 内の当該 **スライス** (Refresh 時 `delta`) |
| **provisional** | [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) の **staleness プローブ** (スナップショット古さの推定) は表示ラベルで区別 (本 Issue 外、[S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) 実装) |
| **分離** | ダッシュボード上、Homebrew 行と `npm` / `Composer` 行は **別行・合算しない** (同一 JSON ファイルの別スライス) |
| **表面** | **Public** = スナップショット読取、パス解決、Custom URL。**SPI (`@_spi(S2JFriend)`)** = スライス merge、delta / fingerprint (§1.4) |
| **状態マシン** | 明示的な XPC 状態機ではなく、**App Group 上の `maintenance-snapshot.json` / `user-state.json` が canonical 状態**。遷移 = 各系の成功 Refresh → 当該スライス merge (§5) |

### 1.1. 命名 (S2J Maintenance Store) `{@maintenance-sharing-spec:s1-1}`

旧仮称 `S2JMaintenanceKit` / `S2JCollaboration` は **廃止** します (本表に統一)。

| 区分 | 名称 | 備考 |
| --- | --- | --- |
| 概念 | **S2J Maintenance Store** | ユーザー向け説明、Issue 用 |
| Swift Package / モジュール | **`S2JMaintenanceStore`** | [s2j-maintenance-store](https://github.com/stein2nd/s2j-maintenance-store) |
| App Group ID (案) | `group.com.s2j.maintenance` | Store 名と独立でよい |
| コンテナ内ディレクトリ (案) | `S2JMaintenance/` | `…/Group Containers/<App Group ID>/S2JMaintenance/` |
| スナップショットファイル | `maintenance-snapshot.json` | ルートは `MaintenanceSnapshot`、中身は `slices.*` |
| ユーザー baseline | `user-state.json` | DTO 型名 **`MaintenanceUserState`** |
| `brew` スライス DTO | **`BrewMaintenanceSlice`** | 旧ドラフト `BrewMaintenanceSnapshot` と同一 JSON 意味 (ルート直下ではなく `slices.brew`) |
| 書込 API | **`MaintenanceSnapshotMerger`** | read → merge **1スライス内1軸** (§5.3) → 原子的 replace。`Writer` / `SnapshotWriter` という名称は使わない |
| `producer` (スライス内) | `"com.s2j.cozyBrew"` 等 | **スライスごと** (`brew` / `npm` / `composer`) |
| Custom URL スキーム | `s2j-cozy-brew://` | 例: `…/open/security` (**仮**) |

### 1.2. Friend アプリケーションと書き込み契約 (v1) `{@maintenance-sharing-spec:s1-2}`

**Friend** = 同一 Developer Team で **当該 App Group に参加** し、`S2JMaintenanceStore` の **`@_spi(S2JFriend)`** を利用する契約アプリケーション (v1: **CozyBrew** + **[S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager)**)。

| 対象 | CozyBrew | CLI Manager | 非 friend (v1) |
| --- | --- | --- | --- |
| App Group コンテナ | ○ (member) | ○ (member) | **× (非参加)** |
| `slices.brew` merge | ○ | × (decode のみ) | 不可 |
| `slices.npm` / `slices.composer` merge | × (decode のみ) | ○ (Adapter 経由) | 不可 |
| `user-state.json` R/W | ○ | ○ | 不可 |
| Custom URL 起動 | 提供元 / 受信 | 主に送信側 | 契約外 |

CozyBrew と [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) は **ファイルに対する OS 権限は同型** (いずれも Group 内 R/W) だが、**アプリケーション契約でスライスを分離** します。他スライスを書き換える実装はバグとみなします (Merger の slice + Bundle ID ガード、§5.3)。

| 主管 (鮮度、canonical) | 駆動元 |
| --- | --- |
| `slices.brew` (outdated / doctor / vulns) | CozyBrew `BrewManager` Refresh |
| `slices.npm` | [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) **`npm` Adapter** |
| `slices.composer` | [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) **`composer` Adapter** |

### 1.3. 非 friend と「Read のみ」(Apple ベストプラクティス) `{@maintenance-sharing-spec:s1-3}`

Apple の App Group は **メンバー間の共有コンテナ資格** であり、**メンバーごとの Read-only / Read-write は指定できません**。そのため次を **v1の前提** とします。

| 層 | v1方針 | 備考 |
| --- | --- | --- |
| **OS (Entitlement)** | friend のみ Group **参加**。非 friend はコンテナ **不可視** (= Read も CUD も不可) | 最小権限・実装単純。Apple が推奨する「明示的メンバーリスト」に合致 |
| **アプリケーション契約 (Store)** | friend は Merger で **担当スライスのみ** CUD。decode は全スライス Read | SPI + slice key。セキュリティ境界ではない |
| **将来 (v1.1+)** | 非 friend に Read が必要なら **XPC ヘルパ** 等で Team ID / Bundle ID 検証のうえ **スナップショットのコピーを返す** | Group に非 friend を入れて「Read だけ」は **実現不能** に近い |

**採用しない (v1):** 非 friend に App Group を付与して **SPI だけで CUD 禁止** と信じる設計 (コンテナ直たたきを防げない)。

### 1.4. SPI 表面 (`@_spi(S2JFriend)`) `{@maintenance-sharing-spec:s1-4}`

Swift の **SPI はコンパイル時の公開範囲** であり、**サンドボックスや App Group の代わりにはなりません**。friend 向け API のベストプラクティスは次のとおりです。

| 推奨 | 内容 |
| --- | --- |
| **モジュール** | 1モジュール `S2JMaintenanceStore` |
| **Public** | `MaintenanceSnapshot` / 各スライス DTO の **decode**、コンテナパス、**read-only** ヘルパ、`MaintenanceUserState` |
| **SPI 名** | **`@_spi(S2JFriend)`** — 短い **利用者 (first-party friend)** 軸。モジュール名の繰り返し (`…StoreSPI`) は避ける |
| **SPI 配下** | `MaintenanceSnapshotMerger`、delta / fingerprint 算出、原子的書き込み |
| **安定性** | SPI 名は **リネーム禁止** 前提で選ぶ。friend アプリケーションは `@_spi(S2JFriend) import S2JMaintenanceStore` ([Swift SPI](https://www.swift.org/documentation/server/guides/libraries.spi.html)) |
| **代替 (規模が大きくなった場合)** | 同一 Package の第二プロダクト `S2JMaintenanceStoreFriend` に **Merger** を分離 (SPI 乱立より明確な場合) |

`S2JMaintenanceAccess` は **ドキュメント上の節名** (friend 専用 API 束) として使ってよいが、**SPI リテラル名としては使いません** (型名と混同しやすい)。

**公開しない (どの層でも):** `BrewManager`、`brew` subprocess、CozyBrew 内 Refresh の生オーケストレーション。

`Application Support` 直下への配置は **`#21` 本番では採用しません** (App Group が正本)。**開発、P1〜 P3** は §2.4。

### 1.5. 用語・表記 `{@maintenance-sharing-spec:s1-5}`

[docs_mod/README.md の用語表](../docs_mod/README.md) と同一です。JSON のスライスキーは常に **小写** (`brew`, `npm`, `composer`)。ユーザー向けラベル **Composer** は UI のみ。

---

## 2. App Group 上の状態ストア `{@maintenance-sharing-spec:s2}`

### 2.1. レイアウト (正本) `{@maintenance-sharing-spec:s2-1}`

```
<Group Containers>/<App Group ID>/
  S2JMaintenance/
    maintenance-snapshot.json    # canonical 件数・鮮度・delta・fingerprints
    user-state.json              # ユーザー acknowledged baseline (両アプリケーション対等 R/W)
```

* **読取:** friend アプリケーションは **`S2JMaintenanceStore` (Public)** でパス解決、decode。
* **書込:** `maintenance-snapshot.json` は friend が **`MaintenanceSnapshotMerger` (`@_spi(S2JFriend)`)** で **担当スライスのみ** merge (§5)。`user-state.json` は friend 同士が **対等** に R/W。

### 2.2. 状態マシンとしての解釈 `{@maintenance-sharing-spec:s2-2}`

CozyBrew 未起動でも **最後に書かれたスナップショットが状態** として残る点が、App Group を選んだ理由です。

| 概念 | 実装対応 |
| --- | --- |
| **状態** | 直近の `maintenance-snapshot.json` + 参照される `user-state.json` |
| **遷移** | 各系の成功 Refresh → **当該スライス** merge → 原子的 replace (`maintenance-snapshot.json` 全体ファイル) |
| **観測** | 他アプリケーションはファイル mtime、`slices.*.generatedAt`、`slices.brew.freshness.*At` 等を読む (プロセス間通知は v1必須ではない) |
| **「新規」表示** | Refresh 由来の `delta` が canonical、staleness プローブは provisional (§1) |

### 2.3. Entitlements (両アプリケーション) `{@maintenance-sharing-spec:s2-3}`

* 仮 App Group ID は §1.1。CozyBrew と [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) の **同一 Team、同一 Group ID** を契約条件とする。
* 詳細な provisioning / sandbox 例外は、実装 Issue で追記 (本ドラフトでは ID の仮置きのみ)。

### 2.4. 開発用ストア (Entitlement 未付与) `{@maintenance-sharing-spec:s2-4}`

P1〜 P3で **App Group 前** に `MaintenanceSnapshotMerger` を検証するためのバックエンドです。**JSON スキーマ、merge 規則は本番と同一**。

| 項目 | 仕様 |
| --- | --- |
| 切替 | `MaintenanceStoreBackend` (実装詳細は Store パッケージ) — 本番は App Group、開発は下記 |
| ディレクトリ override | 環境変数 **`S2J_MAINTENANCE_STORE_ROOT`** が設定されていれば、その直下に `S2JMaintenance/` を作成して正本と同レイアウト (§2.1) |
| 未設定時 | ユニットテスト、Preview では **in-memory** または一時ディレクトリ (実装選択可) |
| P4 | Entitlement 付与後は **override なし** で App Group を正本とする |

---

## 3. `MaintenanceSnapshot` (schema v1) `{@maintenance-sharing-spec:s3}`

* **ルート `schemaVersion`:** `1`
* **ルート `slices`:** `brew` (必須 v1)、`npm` / `composer` (省略可、`null` 可) — **[S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) 実装前は null**
* **スライス内 `producer`:** brew は `"com.s2j.cozyBrew"` 等 (系ごと)
* 書き込み: **原子的置換** (temp + `replaceItemAt`) — merge は **1スライス差し替え** のうえファイル全体を replace

### 3.1. JSON 骨格 (例) `{@maintenance-sharing-spec:s3-1}`

`#21` / `#22` の CozyBrew 単独フェーズでは **`slices.brew` のみ** を書き、`npm` / `composer` はキー省略または `null` 固定でかまいません。

```json
{
  "schemaVersion": 1,
  "slices": {
    "brew": {
      "producer": "com.s2j.cozyBrew",
      "generatedAt": "2026-11-27T06:00:00Z",
      "previousGeneratedAt": "2026-11-26T06:00:00Z",
      "brewVersion": "5.0.6",
      "counts": {
        "outdatedFormulae": 3,
        "outdatedCasks": 1,
        "doctorWarnings": 0,
        "vulnerableFormulaCount": 2,
        "openVulnerabilityCount": 5
      },
      "freshness": {
        "outdatedAt": "2026-11-27T05:58:00Z",
        "doctorAt": "2026-11-27T05:50:00Z",
        "vulnsAt": "2026-11-27T06:00:00Z"
      },
      "complete": {
        "vulnsScan": true
      },
      "capabilities": {
        "vulnsCommand": true
      },
      "delta": {
        "outdatedFormulaeAdded": ["foo"],
        "outdatedFormulaeRemoved": [],
        "doctorWarningsDelta": 0,
        "vulnerableFormulaeAdded": ["bar"],
        "vulnerableFormulaeRemoved": [],
        "openVulnerabilityCountDelta": 2
      },
      "fingerprints": {
        "outdated": "sha256:…",
        "doctor": "sha256:…",
        "vulns": "sha256:…"
      }
    },
    "npm": null,
    "composer": null
  }
}
```

### 3.2. フィールド意味 (`slices.brew`) `{@maintenance-sharing-spec:s3-2}`

表のフィールドパスは、特記なき限り **`slices.brew.`** 接頭を持つものとして読みます。

| 区分 | フィールド | 更新トリガー |
| --- | --- | --- |
| メタ | `generatedAt`、`previousGeneratedAt`、`brewVersion` | **1回の merge 成功**ごとに `generatedAt` / `previousGeneratedAt` を更新 (§5.3) |
| 件数 | `counts.*` | 今回触った軸のみ上書き。他軸の `counts` は **ディスク上の現値を維持** |
| 鮮度 | `freshness.*At` | 今回触った軸のみ上書き |
| 品質 | `complete.vulnsScan`、`capabilities.vulnsCommand` | vulns 軸 merge 時。[brew-vulns-spec.md §3.2](brew-vulns-spec.md) (brew CLI `complete` との対応) |
| 差分 | `delta.*` | 今回触った軸の delta のみ上書き。他軸の `delta` フィールドは **維持** |
| 指紋 | `fingerprints.*` | 今回触った軸のみ上書き。形式は §4 |

**merge 粒度:** 1回の Refresh 成功 = **1軸** (outdated / doctor / vulns) の部分 merge。スライス全体の一括再生成は行いません。

**`#22` 未実装期間:** `slices.brew.counts.vulnerableFormulaCount` / `openVulnerabilityCount` は `null`、`freshness.vulnsAt` は省略可、`capabilities.vulnsCommand` は `false`。[S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) は **null を「未取得」** と表示。

### 3.3. `slices.npm` / `slices.composer` のスキーマ所在 `{@maintenance-sharing-spec:s3-3}`

| スライス | v1 (CozyBrew フェーズ) | スキーマ正本 |
| --- | --- | --- |
| `brew` | 本ファイル §3.1 | 本ファイル (`docs/maintenance-sharing-spec.md`) |
| `npm` | キー省略または `null` | **[S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) リポジトリ SPEC** (本ファイルは merge 規則 §5.2のみ) |
| `composer` | 同上 | 同上 |

### 3.4. `MaintenanceUserState` (`user-state.json` v1) `{@maintenance-sharing-spec:s3-4}`

friend アプリケーションが **対等** に R/W する acknowledged baseline。スナップショットの `fingerprints` と対で使います。

* **`schemaVersion`:** `1`
* 書き込み: merge または置換 (実装は Store パッケージ)。**Merger とは別 API** (同時実行は §5.4)

```json
{
  "schemaVersion": 1,
  "acknowledgments": {
    "brew": {
      "outdated": { "acknowledgedAt": "2026-11-27T12:00:00Z", "fingerprint": "sha256:abcdef…" },
      "doctor": { "acknowledgedAt": null, "fingerprint": null },
      "vulns": { "acknowledgedAt": null, "fingerprint": null }
    },
    "npm": null,
    "composer": null
  }
}
```

| 系 | 主に更新する friend | 備考 |
| --- | --- | --- |
| `acknowledgments.brew.*` | CozyBrew (UI で確認操作) | CLI Manager も契約上 R/W 可 |
| `acknowledgments.npm` / `composer` | CLI Manager (将来) | v1は `null` 可 |

`fingerprint` 文字列形式は §4 (`sha256:` + `hex` 64文字) と同一です。

---

## 4. fingerprint 算出 (`@_spi(S2JFriend)`) `{@maintenance-sharing-spec:s4}`

同一ロジックを **friend アプリケーションがコピーしません** (§1.4)。

| 段階 | 置き場 |
| --- | --- |
| P0〜 P2 | `CozyBrewCore` 内 `@_spi(S2JFriend)` (暫定。または `Maintenance/` サブフォルダー) |
| **P4以降 (現行)** | 共有 SPM **`S2JMaintenanceStore`** — [s2j-maintenance-store](https://github.com/stein2nd/s2j-maintenance-store) 正本 (App Group パス、decode、Merger、SPI) |

| 軸 | 入力 (canonical) | 格納形式 |
| --- | --- | --- |
| `outdated` | ソート済み outdated formula + cask **name@version** 列 | `sha256:` + **小文字 `hex` 64文字** |
| `doctor` | Warning `title` 列 (順序依存を避けるためソート) | 同上 |
| `vulns` | ソート済み `(formula, openVulnerabilityId)*` | 同上。`slices.brew.complete.vulnsScan == false` でも算出可だが `user-state` 更新は UI で注意 |

`user-state.json` の契約は §3.4。CozyBrew は **Refresh 成功後** に `slices.brew.fingerprints` を更新しうる (確認済み baseline の無効化を UI で通知)。

---

## 5. 誰がいつ書き込むか `{@maintenance-sharing-spec:s5}`

### 5.1. `slices.brew` (CozyBrew) `{@maintenance-sharing-spec:s5-1}`

| イベント | 更新する `counts` / `freshness` | `delta` |
| --- | --- | --- |
| `refreshApplicationState()` 成功 | outdated (+ taps は counts 外でも可、v1は outdated のみ必須) | outdated 軸 |
| `refreshDoctorWarnings()` 成功 | doctor | doctor 軸 |
| `refreshSecuritySnapshot()` 成功 | vulns | vulns 軸 |
| 部分的失敗 | 成功した軸のみ更新。失敗軸は **前回スライス値を維持** |

### 5.2. `slices.npm` / `slices.composer` ([S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager)) `{@maintenance-sharing-spec:s5-2}`

| イベント | 主管 |
| --- | --- |
| `npm` audit / global setup 鮮度 Refresh 成功 | [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) Adapter → **`npm` スライス** merge |
| `composer` 同様 | **`composer` スライス** merge |

スキーマ詳細は [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) 側 SPEC で定義 (本ファイルは **キー存在と merge 規則** のみ契約)。

**実装手戻り防止 (P1):** `MaintenanceSnapshotMerger` を導入し、doctor / outdated は **既存 Refresh からも** merge (最初は vulns 関連フィールド null のまま)。バックエンドは §2.4。

### 5.3. `MaintenanceSnapshotMerger` 契約 `{@maintenance-sharing-spec:s5-3}`

| 項目 | 仕様 |
| --- | --- |
| 入口 | `@_spi(S2JFriend)` のみ。呼び出しは **friend アプリケーションから Store 経由** (生のファイル直書き禁止) |
| 1呼び出し | **`slice`** (`brew` / `npm` / `composer`) + **`axis`** (スライス内の更新単位。brew は `outdated` / `doctor` / `vulns`) + **当該軸の payload** |
| アルゴリズム | 1. 現行 JSON を decode →2. 担当スライスのみ部分更新 →3. スライス `generatedAt` 更新 →4. 原子的 replace |
| slice ガード | 呼び出し元 **Bundle ID** と slice の許可表 (§1.2) を Merger 内で検証。不一致は **エラー** (テストで固定) |
| delta | 当該軸の delta **のみ** 計算・上書き。他軸の `delta` キーは read した現値を維持 |

### 5.4. 同時書き込みと競合 `{@maintenance-sharing-spec:s5-4}`

| 状況 | 方針 |
| --- | --- |
| 異なるスライス (brew vs npm) が同時 merge | **単一ファイル**のため競合しうる。Merger は **プロセス間ファイルロック** (`flock` 等) で read-modify-write を直列化 |
| 同一スライス・異なる軸 (例: outdated と vulns) | 同上。ロック区間内で最新 JSON を読み、各軸 merge は順次実行 |
| `user-state.json` と `maintenance-snapshot.json` | 別ファイル。それぞれ Merger / UserState API が独自にロック |
| 失敗時 | ロック取得タイムアウトは呼び出し元にエラー。ディスク上の最後の成功スナップショットを正とする |

```mermaid
flowchart TB
  subgraph cozy [CozyBrew]
    R1[refreshApplicationState]
    R2[refreshDoctorWarnings]
    R3[refreshSecuritySnapshot]
  end
  subgraph cli [S2J CLI Manager]
    A1[npm Adapter]
    A2[composer Adapter]
  end
  M[MaintenanceSnapshotMerger]
  F[(App Group\nmaintenance-snapshot.json)]
  R1 --> M
  R2 --> M
  R3 --> M
  A1 --> M
  A2 --> M
  M -->|slices.brew| F
  M -->|slices.npm/composer| F
  F -->|Public decode| CLI
  F -->|Public decode| cozy
```

---

## 6. Public API 表面 `{@maintenance-sharing-spec:s6}`

| 種別 | 内容 | 消費者 |
| --- | --- | --- |
| ファイル読取 | `maintenance-snapshot.json` decode | [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) |
| Custom URL (仮) | `s2j-cozy-brew://open/outdated` / `…/warnings` / `…/security` | [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager)、Spotlight 等 |
| 起動不要 | 最終スナップショットはディスクに残る | ダッシュボード |

**公開しない:** `BrewManager`、`brew` subprocess、delta ロジックの重複実装。

---

## 7. CLI Manager ダッシュボード行 (契約) `{@maintenance-sharing-spec:s7}`

| 行 | データ源 | 表示例 |
| --- | --- | --- |
| Homebrew Outdated | `slices.brew.counts.outdated*` + `slices.brew.freshness.outdatedAt` | 独立行 |
| Homebrew Warnings | `slices.brew.counts.doctorWarnings` | doctor ≠ CVE |
| Homebrew Security | `slices.brew` の vulns 件数・`complete.vulnsScan` | **`#22` 実装後のみ** |
| `npm` / `Composer` | `slices.npm` / `slices.composer` (未実装時は null) | Homebrew と **合算しない** |

`delta.vulnerableFormulaeAdded` 等 (`brew` スライス内) で「新規」ハイライト (canonical)。staleness プローブ結果は **「推定」** ラベル ([S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) 側仕様)。

---

## 8. 実装段階と `#22` の接続 (手戻り最小化) `{@maintenance-sharing-spec:s8}`

[docs_mod/README.md の P0–P5](../docs_mod/README.md) と対応します。

| 順 | README | 作業 | `#21` | `#22` |
| --- | --- | --- | --- | --- |
| 1 | P0 | schema v1 + **`MaintenanceSnapshotMerger` 骨格** + `@_spi(S2JFriend)` fingerprints (vulns null) | ○ | 型先行 |
| 2 | P1 | `BrewVulnsParser` + `refreshSecuritySnapshot` + Merger (§2.4開発バックエンド可) | Merger に vulns 軸接続開始 | ○ |
| 3 | P2– P3 | Security UI + **brew 三軸 merge 完了** | 件数一致テスト | ○ |
| 4 | P4 | **App Group** + **`S2JMaintenanceStore`** (friend 両方) | ○ | `slices.brew` そのまま |
| 5 | P5 | `user-state.json` (§3.4) | ○ | `fingerprints.vulns` |

**避けること (Bad):** `#22` で UI だけ先に作り、件数をローカル computed のみに置いてスナップショットを後付け。  
**推奨:** P1で **Merger + `BrewVulnsSummary`** を doctor/outdated と同時にそろえる ([docs_mod/README.md](../docs_mod/README.md))。

---

## 9. Acceptance Criteria (追跡用) `{@maintenance-sharing-spec:s9}`

Issue `#21` チェックリストとの対応:

| 区分 | 本ドラフト |
| --- | --- |
| ドキュメント | 本ファイル §2–§7 (正本 `docs/maintenance-sharing-spec.md`) |
| CozyBrew 実装 | §5 (`brew` スライス Merger)、§4 (SPI)、Refresh フック |
| `#22` 連携 | §3 (`slices.brew`)、[brew-vulns-spec.md §3–§6](brew-vulns-spec.md) |
| 非目標 | [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) staleness 実装、iCloud |

---

## 10. 参照 `{@maintenance-sharing-spec:s10}`

* [#22 仕様](brew-vulns-spec.md)
* 現行 `BrewEnvironmentSnapshot` — **「環境」画面専用** であり、本スナップショットとは別物 (混同禁止)
* `NotificationCenter` `cozyBrewNavigateToWarnings` / `cozyBrewNavigateToEnvironment` / `cozyBrewNavigateToSecurity` — 同一プロセス UI のみ。本契約の外部 API ではない
