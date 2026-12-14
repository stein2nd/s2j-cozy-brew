# docs_mod — Issue `#21` / `#22` 索引

**仕様の正本は `docs/` に移しました。**

| Issue | 正本 (`docs/`) |
| --- | --- |
| [#22](https://github.com/stein2nd/s2j-cozy-brew/issues/22) `brew vulns` | [brew-vulns-spec.md](../docs/brew-vulns-spec.md) |
| [#21](https://github.com/stein2nd/s2j-cozy-brew/issues/21) メンテナンス共有 | [maintenance-sharing-spec.md](../docs/maintenance-sharing-spec.md) |

入口: [specs.md](../docs/specs.md)

---

## 用語・表記統一 `{@docs_mod_readme:s-h001}`

| 概念 | 推奨表記 |
| --- | --- |
| 製品 | **CozyBrew** (本文) / **S2J CozyBrew** (ドキュメントタイトル) |
| 共有基盤 | **S2J Maintenance Store** / モジュール `S2JMaintenanceStore` |
| ルート JSON 型 | `MaintenanceSnapshot` |
| brew 部分 | `BrewMaintenanceSlice` / JSON キー `slices.brew` |
| 書込 API | **`MaintenanceSnapshotMerger`** |
| SPI | **`@_spi(S2JFriend)`** |
| JSON スライスキー | `brew`, `npm`, `composer` (小写) |
| 画面ラベル | **Warnings** / **Security** — バッジ混用禁止 |

契約の詳細は [maintenance-sharing-spec.md §1](../docs/maintenance-sharing-spec.md) を正とします。

---

## 手戻り最小化の実装順 (P0– P5) `{@docs_mod_readme:s-p0-p5}`

```mermaid
flowchart LR
  P0[P0 契約・用語] --> P1[P1 vulns + Merger]
  P1 --> P2[P2 Security UI]
  P1 --> P3[P3 Merger 全軸]
  P3 --> P4[P4 App Group]
  P2 --> P5[P5 user-state]
```

| README | [maintenance-sharing-spec.md §8](../docs/maintenance-sharing-spec.md) | 概要 |
| --- | --- | --- |
| **P0** | 手順1 | schema v1・命名 |
| **P1** | 手順1–2 | vulns コア + `MaintenanceSnapshotMerger` (§2.4開発バックエンド可) |
| **P2** | 手順3 | Security UI |
| **P3** | 手順2–3完了 | brew 三軸 merge |
| **P4** | 手順4 | App Group + `S2JMaintenanceStore` |
| **P5** | 手順5 | `user-state.json` (§3.4) |

**連携先:** [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager)。Homebrew 行は `slices.brew` (CozyBrew 主管 merge)。
