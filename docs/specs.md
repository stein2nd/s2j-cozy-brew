# S2J CozyBrew — 仕様書の起点

本ドキュメントでは、Swift アプリケーション「S2J CozyBrew」の仕様を細分化した各ファイルへのリンクを提供します。

* 本アプリケーションの設計は、下記の共通 SPEC に準拠します。
    * [Swift/SwiftUI 共通仕様](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC.md)
* 下記は、本アプリケーション固有の仕様をまとめたものです。

---

## 仕様書一覧 `{@specs:s-h001}`

| ファイル | 役割 |
| --- | --- |
| [overview.md](overview.md) | プロジェクトの存在理由・目的・要件ゴールの明文化 |
| [architecture.md](architecture.md) | コード構造と責務の明文化 |
| [workspace_shell_spec.md](workspace_shell_spec.md) | メイン UI 骨格 (`MainWorkspaceShell`、Pane 分割 — CLI Manager 同型) |
| [brew_integration_spec.md](brew_integration_spec.md) | brew CLI 契約・バイナリ検出・プロセス実行の定義 |
| [brew-vulns-spec.md](brew-vulns-spec.md) | `brew vulns`、Security UI、`slices.brew` 脆弱性軸 (Issue `#22`) |
| [maintenance-sharing-spec.md](maintenance-sharing-spec.md) | S2J Maintenance Store、App Group、他アプリケーション連携 (Issue `#21`) |
| [models_spec.md](models_spec.md) | Formula / Cask / Tap モデル (`brew info --json=v2`) の定義 |
| [ux_flows_spec.md](ux_flows_spec.md) | 初回起動・パッケージ操作の UX フロー定義 |
| [security_spec.md](security_spec.md) | 権限・サンドボックス・スクリプト実行・アクセシビリティの定義 |
| [design_spec.md](design_spec.md) | デザイン・ブランディングの定義 |
| [dependency_updates.md](dependency_updates.md) | npm / SPM (`swift-deps.sh` / `swift:ncu`)、`ack:generate` (`link-spm-path-packages-for-ack` / `path`: SPM)、`docs:heading-tags`、リリース補助 (`release-commit-lib` 系・`.notice.json`)、Periphery (`.periphery.yml` / `lint-periphery.sh`)、リリースチェックリスト (fork Syft) |
| [ack-sbom-license-trace.md](ack-sbom-license-trace.md) | Acknowledgements SBOM / Notice の License、Copyright トレース、上流 vs fork Syft 比較 |
| [testing_spec.md](testing_spec.md) | テスト層、CI 範囲 (brew / UI / スナップショット) |
| [status.md](status.md) | **実装状況の入口** (スナップショット、focus 一覧) |

---

## その他ドキュメント `{@specs:s-h002}`

* [status.md](status.md) - 実装状況のスナップショット (詳細は `SPEC.md` §11 / §12が正本)
* [SPEC.md](SPEC.md) - 実装状況サマリ、Backlog、品質評価、Appendix (従来の統合仕様書)
* [SPEC_STRUCTURE.md](SPEC_STRUCTURE.md) - 仕様書の細分化の考え方と S2J Cozy Brew への適用
