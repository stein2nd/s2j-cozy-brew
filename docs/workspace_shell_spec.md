# S2J Cozy Brew — Workspace shell 仕様

> **状態:** 確定案。**S2J Cozy Brew 固有** (Homebrew 軸、ファイル対応) の正本です。  
> **横断 (導入判断、プロトコル、ペイン種別):** [xcode-common-specs WORKSPACE_SHELL.md](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/WORKSPACE_SHELL.md)。ファイル対応は [COMMON_SPEC.md §4](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC.md)。CLI Manager との差分参照: [workspace_shell_spec.md](https://github.com/stein2nd/s2j-cli-manager/blob/main/docs/workspace_shell_spec.md)。

---

## 1. 設計原則 `{@workspace_shell_spec:s1}`

| 原則 | Cozy Brew での実装 |
| --- | --- |
| 2層 | (1) **シェル** — サイドバー選択 (`SidebarItem`) (2) **Pane** — Warnings / Formulae … の中身 |
| 状態の正本 | `BrewManager` + `S2JSourceListAdapter.selectedSidebarItem` |
| View 分割 | `MainWindowView` (アプリケーション chrome) → `MainWorkspaceShell` → `BrewWorkspaceDetail` + `BrewWorkspaceProvider` |

Homebrew は単一エコシステムのため、CLI Manager のルートタブ (`RootShellView`) は **ありません**。

---

## 2. ファイル対応表 `{@workspace_shell_spec:s2}`

| 責務 | ファイル |
| --- | --- |
| ルート (移行シート、一括 Upgrade 等) | `MainWindowView.swift` |
| `NavigationSplitView` + ツールバー Refresh | `MainWorkspaceShell.swift` |
| 詳細ペイン (検索バー + NavigationStack) | `BrewWorkspaceDetail.swift` |
| Pane 契約、ルーティング | `BrewWorkspaceProviding.swift` |
| 選択時の `BrewManager` 操作コンテキスト | `BrewWorkspaceContext.swift` |
| 一覧、Warnings 等の Pane 本体 | `BrewWorkspacePanes.swift` |
| 検索バー、カタログページバー | `WorkspaceSharedUI.swift` |
| 検索 `Environment` | `WorkspaceSearchEnvironment.swift` |
| サイドバー項目列挙 | `BrewWorkspaceSection.swift` (`SidebarItem`) |
| Source List 橋渡し、件数バッジ表示 | `S2JSourceListAdapter.swift` / `CozyBrewSourceListSidebar` (`SourceListCountBadgeFormat`) |
| カタログ件数 (バッジ用合計) | `BrewManager+CatalogBadge.swift` (`CozyBrewService`) |

---

## 3. シェル手順 (固定順序) `{@workspace_shell_spec:s3}`

`MainWorkspaceShell` / `BrewWorkspaceDetail` が踏む順序:

1. ユーザーが Source List で項目選択 → `S2JSourceListAdapter`
2. `BrewWorkspaceDetail` が `BrewWorkspaceProvider.onSelect` (遅延 refresh)
3. `BrewWorkspaceProvider.pane(for:)` で詳細ペイン構築
4. Formulae / Casks は `CatalogPageRangeBar` (`WorkspaceSharedUI`) + `PackageListView`

---

## 4. CLI Manager との差分 (意図的) `{@workspace_shell_spec:s4}`

| 項目 | Cozy Brew | CLI Manager |
| --- | --- | --- |
| ルートタブ | なし | TOP / Homebrew / npm / Composer |
| セットアップ Picker | なし | `WorkspaceSetupHeader` |
| ワークスペースログ | なし | `WorkspaceLogFooter` |
| Catalog | Formulae + Casks | Packages (npm / Composer) |
| Taps サイドバー | あり | なし |
| パッケージ詳細 | `NavigationStack` 戻る | Pane 内実装 |

---

## 改訂履歴 `{@workspace_shell_spec:s-h005}`

| 日付 | 内容 |
| --- | --- |
| 2026-12-04 | `MainWorkspaceShell` 分割、`WorkspaceSharedUI` (ページバー `LazyVGrid`)、`SourceListCountBadgeFormat` を追記 |
| 2026-12-04 | 初版: `MainWorkspaceShell` 導入に伴い CLI Manager 同型の骨格を明文化 |