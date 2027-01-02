# Cozy Brew — Acknowledgements SBOM ライセンス・著作権トレース

Notice 表の `(unknown)` / 空の Copyright が **どの SPDX フィールド由来か** を追うためのホスト手順です。

**正本 (手順・用語):** [s2j-acknowledgements `sbom-license-copyright-trace.md`](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/sbom-license-copyright-trace.md)  
**設計ドラフト:** [ADR-008](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/decisions/008-spm-sbom-license-and-copyright.md)  
**Acknowledgements 検証記録:** [test-results.md の `Cozy Brew-sbom-trace` 行](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/test-results.md) (マージ前はローカル差分)

## **ADR-008** D4: `.notice.json` と表示時 l10n `{@cozy-ack-trace:s-h001}`

| 成果物 | 役割 |
| --- | --- |
| [`ACKNOWLEDGEMENTS.md`](../CozyBrewApp/Resources/ACKNOWLEDGEMENTS.md) | onot 生成 Markdown (コンポーネント表・ライセンス全文。監査・配布の正本) |
| [`ACKNOWLEDGEMENTS.notice.json`](../CozyBrewApp/Resources/ACKNOWLEDGEMENTS.notice.json) | 同パイプラインが出力する **ボイラープレート JSON** (`ack:generate` / ADR-010) |
| About UI 見出し・導入文 | **`pipeline.noticeLocale` による生成時の固定翻訳は使わない**。バンドル JSON + [s2j-about-window](https://github.com/stein2nd/s2j-about-window) の `notice.*` で **表示時**に en/ja |

リリース追跡: [`release-commit-lib.sh`](../scripts/release-commit-lib.sh) が `output` の `.md` に対し **`.notice.json`** を追跡パスに追加。

**`path:` SPM (ローカル `s2j-about-window`):** [`Package.resolved`](../Package.resolved) の **pins に載らない**のは SwiftPM の仕様 (リモートのみ pin。[dependency_updates.md §path](dependency_updates.md) の `path:` 依存と `Package.resolved`)。`partial-1` (checkouts) は [`link-spm-path-packages-for-ack.mjs`](../scripts/link-spm-path-packages-for-ack.mjs) が `project.yml` の `path:` を rsync ミラーしたあとでないと **s2j-about-window 行が欠ける** (Syft は checkouts 一括スキャンで symlink 先をたどらない)。

## Fork Syft (Notice enrichment) `{@cozy-ack-trace:s-fork-syft-notice-enrichment}`

本番 [`ack.config.json`](../ack.config.json) は **`tools.syftPath`**: `../syft/bin/syft` ([stein2nd/syft](https://github.com/stein2nd/syft) fork) と **`syft.extraArgs`** で Notice filesystem enrichment を有効にします。`npm run ack:generate` の前に隣接 clone をビルドしてください。

```bash
cd ../syft/docs_mod && npm run build:go
cd ../s2j-cozy-brew && npx s2j-acknowledgements doctor
```

Acknowledgements は `tools.syftPath` を解決します ([s2j-acknowledgements `pipeline.md`](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/pipeline.md))。**`tools.syftPath` は `@s2j/acknowledgements` v0.5.0以降** を前提にしています。fork 仕様の正本は [syft `docs_mod` ADR-001 #12](https://github.com/stein2nd/syft/blob/main/docs_mod/decisions/001-notice-filesystem-enrichment.md) です。

## 上流 Syft vs fork — Acknowledgements 成果物 A/B (2026-12-13) `{@cozy-ack-trace:s-h003}`

**同一** Release `.app` / `SourcePackages/checkouts`、**同一** `ack.config.json` 土台 (Feluda、`packageOverrides`、`noticeDenylist` 等) で、**Syft 実行体だけ** を差し替えて Acknowledgements パイプライン全体を2通り走らせ、`ACKNOWLEDGEMENTS.md` と SBOM を比較しました。

| 構成 | Syft | `syft.extraArgs` | 成果物パス |
| --- | --- | --- | --- |
| **上流** | PATH 上の [anchore/syft](https://github.com/anchore/syft) **v1.57.2** (Homebrew) | なし | `build/oss-notice/ACKNOWLEDGEMENTS.upstream.md`、`build/oss-notice-upstream/*.spdx.json` |
| **fork (正本)** | [`tools.syftPath`](../ack.config.json) → `../syft/bin/syft` ([`s2j/notice-filesystem-enrichment`](https://github.com/stein2nd/syft/tree/s2j/notice-filesystem-enrichment)、`b0472774` ビルド) | `--notice-filesystem-enrichment`、`--notice-filesystem-enrichment-copyright` | `CozyBrewApp/Resources/ACKNOWLEDGEMENTS.md`、`build/oss-notice/*.spdx.json` |

| 項目 | 値 |
| --- | --- |
| ホスト | S2J Cozy Brew **v1.2.0** (build **8**) |
| Acknowledgements | `@s2j/acknowledgements` **v0.5.0** |
| 上流生成ログ | `packageOverrides: patched 1 row(s)` (`textual@0.5.0` → **MIT**) |
| fork 生成ログ | `packageOverrides: patched 0 row(s)` (Syft が先に SPDX 化、override は no-op) |

### SBOM (`licenseDeclared` 集計) `{@ack-sbom-license-trace:s-sbom-licensedeclared}`

| SPDX | 構成 | `packages[]` | missing_or_noassertion | その他 SPDX |
| --- | --- | ---: | ---: | --- |
| partial-1 | 上流 | 34 | **31** | GPL-3.0-or-later **3** |
| partial-1 | fork | 34 | **25** (**−6**) | MIT **5**、GPL-3.0-or-later **3**、`MIT AND LicenseRef-…` **1** |
| マージ + Feluda | 上流 | 24 | **19** | GPL-3.0-or-later **4**、MIT **1** |
| マージ + Feluda | fork | 24 | **15** (**−4**) | GPL-3.0-or-later **4**、MIT **4**、`MIT AND LicenseRef-…` **1** |

### Notice `Components` 表 (24行、上流 vs fork) `{@ack-sbom-license-trace:s-notice-components-vs-fork}`

| 指標 | 上流 | fork |
| --- | ---: | ---: |
| License `(unknown)` 行 | **19** | **15** |
| `s2j-*` の Copyright 列 | 空 (従来どおり) | fork で FSF + プレースホルダ (**2026-12-14:** Acknowledgements **v0.5.1** で **表分裂のみ** 解消、[§ focus #8](#ack-v051--notice-表-focus-8-再生成-2026-12-14-ack-sbom-license-trace-s-ack-v0-notice-focus)) |
| MIT 系の Copyright 列 | 空 (`textual` のみ override で埋まる) | `swift-concurrency-extras`×3 / `swiftui-math` / `textual` で取得 |

**License 列だけが変わった行 (5件)**

| パッケージ | 上流 | fork |
| --- | --- | --- |
| `swift-concurrency-extras` **v1.3.1 / v1.3.2 / v1.4.3** | `(unknown)` | **MIT** |
| `swiftui-math` **v0.1.0** | `(unknown)` | **MIT** |
| `textual` **v0.5.0** | **MIT** (`packageOverrides`) | **MIT AND LicenseRef-f4ef…** (Syft 複合 SPDX) |

**変化なしの例:** `swift-syntax@602.0.0` ほか **バケツ3** — 両構成とも `(unknown)`。

### 代表パッケージ (マージ SBOM) `{@ack-sbom-license-trace:s-sbom}`

| パッケージ | 上流 | fork |
| --- | --- | --- |
| `textual@0.5.0` | `MIT` / `Copyright (c) 2024 …` (override 後) | `MIT AND LicenseRef-…` / 同一 Copyright |
| `swift-concurrency-extras@1.4.3` | `NOASSERTION` | **MIT** / Point-Free |
| `s2j-source-list@2.0.27` | GPL / Copyright `NOASSERTION` | GPL / **GPL 抜粋** (Notice 表に漏れ) |
| `swift-syntax@602.0.0` | `NOASSERTION` | `NOASSERTION` |

### 解釈・フォローアップ `{@ack-sbom-license-trace:s-h007}`

* **配布正本** は **fork** 生成の [`ACKNOWLEDGEMENTS.md`](../CozyBrewApp/Resources/ACKNOWLEDGEMENTS.md) ([`ack.config.json`](../ack.config.json))。上流のみでは **バケツ2** MIT 行が **`(unknown)` のまま** 残る。
* **バケツ2** (checkout + root LICENSE) の改善は [§ cataloger 実験 (2026-12-11)](#syftextraargs--cataloger-実験-2026-12-11-cozy-ack-traces-s-cataloger-syft) では得られず、**fork Notice enrichment** で初めて SBOM / Notice に反映。
* **バケツ3** (`Package.resolved` 由来メタ) は両構成で未改善 → 案 D / `packageOverrides`。
* **Copyright:** fork の `--notice-filesystem-enrichment-copyright` は MIT 系で有効。GPL 製品は **抽出ノイズ** あり → fork 側または onot 表マッピングで絞る。
* `textual` は上流では **override 必須**、fork では Syft が SPDX 化するが **表現が複合 SPDX**。単一 **MIT** にそろえるなら override を維持し SBOM 後段で正規化する案を検討。**パッケージ正体** は [gonzalezreal/textual](https://github.com/gonzalezreal/textual) **0.5.0** — SPM 経路は **`s2j-about-window` → textual** (About の `Textual`)。

### Acknowledgements **v0.5.1** — Notice 表 **focus #8** 再生成 (2026-12-14) `{@ack-sbom-license-trace:s-ack-v0-notice-focus}`

[@s2j/acknowledgements **v0.5.1**](https://github.com/stein2nd/s2j-acknowledgements) (`collapseSpdxCopyrightTextForNoticeTables` — Feluda の前に `copyrightText` 改行を **`; `** に) + **fork Syft** で `ack:generate` を再実行したホスト記録です。

| 項目 | 値 |
| --- | --- |
| コマンド | `s2j-acknowledgements generate --config ack.config.json --verbose` → `sync-ack-host-from-package.mjs` |
| 成果物 | [`ACKNOWLEDGEMENTS.md`](../CozyBrewApp/Resources/ACKNOWLEDGEMENTS.md) `_Generated: 2026-12-14_` |
| verbose | `copyright collapsed 0 row(s)` (SBOM 時点で折りたたみ対象の改行なし。`swiftui-math` は fork 出力がすでに `; ` 区切り1行) |
| overrides | `packageOverrides: patched 0 row(s)` |

| 観点 | 2026-12-13以前 (表分裂) | 2026-12-14 (Acknowledgements v0.5.1 + fork) |
| --- | --- | --- |
| **`s2j-*` Copyright 列** | GPL 本文断片で **Components 表が複数物理行に分裂** | **1行1パッケージ** (セル内は FSF + GPL テンプレ `Copyright (C) <year> <name of author>` が残る) |
| **`swiftui-math@0.1.0`** | 改行で表が割れることがあった | **1セル** — `…Guille Gonzalez; …SwiftMath; …iosMath` |
| **`textual@0.5.0`** | 複合 SPDX | 据え置き **`MIT AND LicenseRef-…`** + Copyright Guille Gonzalez |

**残タスク (focus #8続き):** `s2j-*` の Copyright **文言** を製品著者にそろえる (fork 抽出改善 or `packageOverrides`)。`textual` の License を単一 **MIT** にするかは **案 C** ([P8](#p8受け入れ-packageoverrides-cozy-ack-trace-s-p8-packageoverrides) / override 監査)。

### 再現 `{@ack-sbom-license-trace:s-h009}`

```bash
cd ../syft/docs_mod && npm run build:go
cd ../s2j-cozy-brew

# fork (正本)
npm run ack:generate:intermediate

# 上流 (比較用 overlay)
node scripts/compare-ack-syft-variants.mjs --write-upstream-config
npx s2j-acknowledgements generate --config build/oss-notice/ack.config.upstream.json --keep-intermediate

# JSON レポート
npm run ack:compare-syft-variants
npm run ack:trace-sbom:partials
```

## いつ使うか `{@ack-sbom-license-trace:s-h010}`

`npm run ack:generate` のあと、依存の License が `(unknown)` のまま残る場合は、**ScanCode を足す前** に、Syft / Feluda / ホスト補完のどこで止まっているかを切り分けます。

## 手順 (短縮) `{@ack-sbom-license-trace:s-h011}`

1. **Release** で `CozyBrewApp` をビルド済みにする (DerivedData に `.app` と `SourcePackages/checkouts`)。
2. 中間 SBOM を残して生成:

```bash
npm run ack:generate:intermediate
```

3. 集計と1件トレース:

```bash
npm run ack:trace-sbom -- --histogram
npm run ack:trace-sbom -- swift-syntax --version 602.0.0
```

4. **Feluda** の効果 (任意): `--skip-feluda` で再生成し、同一パッケージの `licenseDeclared` を比較 ([Acknowledgements CLI](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/cli.md))。

5. **checkout 突合:** `generate --verbose` の `syft scan dir:…/SourcePackages/checkouts` パス直下に、該当リポが **実ディレクトリとして存在するか** を確認 (ない場合は Syft が lock / 埋め込み成果物から検出しているだけ、など)。**`path:` SPM** では Xcode が checkout を作らないことがある — ローカル開発時は `ack:generate` 前の [`link-spm-path-packages-for-ack.mjs`](../scripts/link-spm-path-packages-for-ack.mjs) で **実ディレクトリ mirror** 済みか確認 (symlink のみでは Syft が検出しない。[dependency_updates.md](dependency_updates.md) のローカル monorepo 節)。

下表はホスト側スナップショットです。集約正本は上記 **Acknowledgements 検証記録** の3行を参照してください。

## Cozy Brew で3件トレース (2026-12-10、上流 Syft) `{@cozy-ack-trace:s-cozy-brew-syft}`

**注:** 以下は **anchore/syft v1.57.2** ベースの初回ホスト記録。fork 有効後の差分は [§ 上流 vs fork — Acknowledgements 成果物 A/B](#上流-syft-vs-fork--ack-成果物-ab-2026-12-13-cozy-ack-trace-s-h002) を正本とする。

| 区分 | Notice 行 | SBOM `licenseDeclared` | Feluda 後 | 解釈 |
| --- | --- | --- | --- | --- |
| **unknown 依存** | `swift-syntax` `602.0.0` `(unknown)` | `NOASSERTION` | **変化なし** (`--skip-feluda` 比較) | Syft SPM スキャン時点で SPDX ID 化されず。Feluda も未補完。**改善レバー:** Syft/cataloger、将来 **ADR-008** オーバーライド。checkouts 直下に `swift-syntax` ソースツリーがなく、埋め込み/解決メタのみの可能性あり |
| **成功 依存** | `s2j-source-list` `2.0.27` `GPL-3.0-or-later` | `GPL-3.0-or-later` | (未比較) | checkout に LICENSE があり Syft が SPDX ID を付与。`copyrightText` は `NOASSERTION` → Notice Copyright 空は **既知** |
| **ホスト** | `S2J Cozy Brew` `1.2.0` | `GPL-3.0-or-later` | — | `applyHostPackageLicense` + `sync-ack-host-from-package.mjs` 経路。期待どおり |

当時の SBOM 集計 (`packages[]` 24件): GPL-3.0-or-later **4** / missing_or_noassertion **20**。

## パイプライン上のファイル `{@ack-sbom-license-trace:s-h013}`

`build/oss-notice/` は `.gitignore` 対象です。**generate 直後** にローカルでトレースを実施します。

| パス | 内容 |
| --- | --- |
| `build/oss-notice/sbom.spdx.json` | マージ後 + `prepareSpdxFile` 済み (Feluda 入力/出力) |
| `build/oss-notice/sbom.partial-0.spdx.json` | `.app` 単体 Syft |
| `build/oss-notice/sbom.partial-1.spdx.json` | `checkouts` Syft |
| `CozyBrewApp/Resources/ACKNOWLEDGEMENTS.md` | oss-notice 成果物 |

## 関連 npm スクリプト `{@ack-sbom-license-trace:s-npm}`

通常リリース用は `ack:generate` のままです (中間ファイルは削除されます)。

| スクリプト | 用途 |
| --- | --- |
| `ack:generate:intermediate` | `--keep-intermediate --verbose` + sync |
| `ack:trace-sbom` | 上記 `trace-ack-sbom.mjs` のラッパー |
| `ack:trace-sbom:partials` | **partial-0** / **partial-1** / マージ SBOM の histogram + `syft version` |
| `ack:syft-ab-checkouts` | **partial-1** の Syft バージョン A/B 集計 (`scripts/syft-ab-checkouts.mjs`、`--scan` で再スキャン) |
| `ack:syft-extraargs-experiments` | **partial-1** の `syft.extraArgs` 相当実験 → `build/oss-notice/syft-ab/extraargs/extraargs-report.json` |
| `ack:compare-syft-variants` | **上流 vs fork** の Notice / SBOM 比較 JSON (`scripts/compare-ack-syft-variants.mjs`) |

## cataloger / Syft バージョン検証 (ADR-008) `{@cozy-ack-trace:s-cataloger-syft-adr-008}`

ライセンス `(unknown)` の主戦場は **Syft の `dir:` スキャンと cataloger** です。正本手順: [ADR-008 § cataloger / Syft バージョンの検証手順](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/decisions/008-spm-sbom-license-and-copyright.md#cataloger--syft-バージョンの検証手順-ホスト-008-spm-sbom-license-and-copyrights-cataloger-syft)。

### Cozy Brew での実施 `{@ack-sbom-license-trace:s-cozy-brew}`

1. `npm run ack:generate:intermediate`: `sbom.partial-0.spdx.json` (.app) と `sbom.partial-1.spdx.json` (checkouts) を残す。
2. `npm run ack:trace-sbom:partials`: `syft version` と partial 別の `licenseDeclared` 集計 (JSON)。
3. (任意) `generate --verbose` の `syft scan dir:…` 行をコピーし、出力先だけ変えて手動再実行。
4. Syft バージョン A/B: 下節。`ack.config.json` の `syft.extraArgs` cataloger 実験は **partial-1** で効果確認してから Acknowledgements 側 ADR を更新。

### 記録スナップショット (2026-12-11) `{@ack-sbom-license-trace:s-h017}`

| 項目 | 値 |
| --- | --- |
| `syft version` | **1.57.2** (Homebrew、darwin/arm64) |
| ホスト | S2J Cozy Brew **v1.2.0**、`ack:generate:intermediate`、Feluda ON |

| SPDX | `packages[]` | missing_or_noassertion | 備考 |
| --- | ---: | ---: | --- |
| `partial-0` (.app) | 2 | 2 | ホストバンドル由来。件数は少ない |
| `partial-1` (checkouts) | 34 | **31** | **NOASSERTION は checkouts 側に集中** → SPM スキャンが論点 |
| `sbom.spdx.json` (マージ後 + prepare + Feluda) | 24 | 20 | `name@version` マージで件数減 |

### 3バケツ (partial-1、2026-12-11) `{@ack-sbom-license-trace:s3}`

`SourcePackages/checkouts` 直下の **実ディレクトリは6件** (Shipping 解決分)。**partial-1** の `packages[]` **34** のうち **25** は checkout ツリーなし (`Package.resolved` 等のメタ由来。`swift-syntax` 含む)。

| バケツ | 件数 (行) | Cozy Brew の観察 |
| --- | ---: | --- |
| **2. ツリーあり** | 9 | うち SPDX 化 **3** (`s2j-*` の GPL-3.0-or-later)。**6** は `NOASSERTION` のままだが root に LICENSE あり (`swift-concurrency-extras`、`swiftui-math`、`textual`) |
| **3. ツリーなし** | 25 | バージョン A/B の期待は低い → 案 D / 案 C |

**2026-12-13 (fork 後):** バケツ2の MIT **4行**は Notice で SPDX 化 ([§ A/B](#上流-syft-vs-fork--ack-成果物-ab-2026-12-13-cozy-ack-trace-s-h002))。**バケツ3由来の `(unknown)` は fork でも **15行** (上流 **19行**) — 件数差はバケツ2のみ。

### Syft バージョン A/B (2026-12-11) `{@ack-sbom-license-trace:s-syft-a-b}`

[ADR-008](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/decisions/008-spm-sbom-license-and-copyright.md) 手順 **4–5**: パッチ差 (v1.57.1↔ v1.57.2) ではなく、**リリースノートで license cataloger 修正があるバージョン** を意図的に選ぶ。

| `syft version` | 選定理由 | partial-1 `packages[]` | missing_or_noassertion | バケツ2 (ツリー + LICENSE なのに `NOASSERTION`) |
| --- | --- | ---: | ---: | --- |
| **1.18.0** | Acknowledgements `recommended-tools` 下限付近 ([2024-12 リリース](https://github.com/anchore/syft/releases/tag/v1.18.0)) | 34 | 31 | 同一の5種 (`swift-concurrency-extras`×3、`swiftui-math`、`textual`) |
| **1.20.0** | [license file / SPDX 修正](https://github.com/anchore/syft/releases/tag/v1.20.0) (#3412、#3626、他) | 34 | 31 | 上と **同一** |
| **1.57.2** | 実運用 (Homebrew) | 34 | 31 | 上と **同一** |

* **同一コマンド** (Acknowledgements verbose 由来): `syft scan dir:{DerivedData}/SourcePackages/checkouts -o spdx-json=… -q` + `ack.config.json` の `scan.exclude` 3件。
* **`licenseDeclared` 差分**: 全 `name@version` で **0** 件 (v1.18.0↔ v1.57.2)。
* **結論 (2026-12-11):** 本ホストでは、**上流 Syft バージョン A/B では `NOASSERTION` は減らない**。次レバーは **`syft.extraArgs` (cataloger)** または **fork Notice enrichment** ([§ 上流 vs fork — A/B](#上流-syft-vs-fork--ack-成果物-ab-2026-12-13-cozy-ack-trace-s-h002))、それでも残る行は **案 C / 案 D** ([Acknowledgements 3バケツ表](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/decisions/008-spm-sbom-license-and-copyright.md))。

再現:

```bash
npm run ack:generate:intermediate
# 任意: build/oss-notice/syft-ab/ に GitHub release から syft-1.18.0 / syft-1.20.0 を配置
npm run ack:syft-ab-checkouts -- --scan
npm run ack:syft-ab-checkouts
```

### `syft.extraArgs` / cataloger 実験 (2026-12-11) `{@ack-sbom-license-trace:s-syft-extraargs-cataloger}`

[ADR-008 手順3](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/decisions/008-spm-sbom-license-and-copyright.md): `ack.config.json` の `syft.extraArgs` は [`runSyftScan`](https://github.com/stein2nd/s2j-acknowledgements/blob/main/src/application/syft.ts) の **末尾にそのまま付与** されます。まず **partial-1** 単体 で `licenseDeclared` histogram を比較します (preset に入れる前にマージ前 JSON で証拠を取る)。

| 実験 (`syft.extraArgs` 相当) | partial-1 | `NOASSERTION` 系 | baseline との `licenseDeclared` 差分 |
| --- | ---: | ---: | ---: |
| (なし) / 明示再現 | 34 | 31 | 0 |
| `--select-catalogers` `+file-content-cataloger` | 34 | 31 | 0 |
| `--select-catalogers` `+binary-classifier-cataloger` | 34 | 31 | 0 |
| `--override-default-catalogers` `directory` | 34 | 31 | 0 |
| `--enrich` `all` | 34 | 31 | 0 |
| `SYFT_LICENSE_CONTENT=all` (環境変数) | 34 | 31 | 0 |
| `--select-catalogers` `swift` | 31 | 31 | **3** (`s2j-*` の GPL 行が落ちる — **採用不可**) |

* **Acknowledgements 経路の確認**: `/tmp/ack-extraargs-test.json` に `"syft": { "extraArgs": ["--enrich", "all"] }` を付けて `generate --keep-intermediate --verbose` → verbose 行末に `--enrich all` が付く。**partial-1** は依然 **31/34**。
* **単一 checkout スキャン** (`dir:checkouts/textual` 等): ディレクトリ直下に **MIT の LICENSE** があっても `textual@0.5.0` は `NOASSERTION` のまま。一方 `dir:checkouts/s2j-source-list` だけでは **`s2j-source-list@2.0.27` = `GPL-3.0-or-later`** (成功例の再現)。→ バケツ2の MIT 行は **cataloger フラグでは SPDX 化されない** 層と判断。
* **結論 (上流のみ):** 試した `extraArgs` / enrich では **バケツ2の6行は改善せず**。`ack.config.json` に **上流向け cataloger フラグは追加しない**。**バケツ2**は [stein2nd/syft](https://github.com/stein2nd/syft) fork の Notice enrichment で対応 ([§ A/B](#上流-syft-vs-fork--ack-成果物-ab-2026-12-13-cozy-ack-trace-s-h002))。

再現:

```bash
npm run ack:generate:intermediate
npm run ack:syft-extraargs-experiments
# JSON: build/oss-notice/syft-ab/extraargs/extraargs-report.json
```

### バケツ3、GPL Copyright 横断 (2026-12-13) `{@ack-sbom-license-trace:s-gpl-copyright}`

[ADR-008](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/decisions/008-spm-sbom-license-and-copyright.md) の **非目標** (バケツ3の License/Copyright 自動100%) と、fork **P2** の既知課題を、ホストで **再現確認** し方針を固定しました (`npm run ack:compare-syft-variants` / [§ A/B](#上流-syft-vs-fork--ack-成果物-ab-2026-12-13-cozy-ack-trace-s-h002))。

| 論点 | 実測 (2026-12-13) | 方針 (Cozy Brew) |
| --- | --- | --- |
| **バケツ3** License | 上流、fork とも `swift-syntax@602.0.0` 等 **15行** が Notice `(unknown)` のまま (fork はバケツ2分だけ **−4**) | **案 D** (スキャン・表ノイズ削減) + **案 C** (必要行のみ `packageOverrides`)。cataloger / `extraArgs` では閉じない |
| **バケツ3** Copyright | ツリーなし行は上流どおり **空** | fork でも自動補完なし → 案 C |
| **GPL `s2j-*` Copyright** | fork で `copyrightText` に **GPL 本文断片** → (2026-12-13) Notice 表が複数行化 |  (2026-12-14) **Acknowledgements v0.5.1** で表分裂は解消、[§ focus #8 再生成](#ack-v051--notice-表-focus-8-再生成-2026-12-14-ack-sbom-license-trace-s-ack-v0-notice-focus)。セル内容の正規化は **fork P2** or **案 C** ([status.md focus #8](status.md#status-focus)) |

### 検証チェックリスト (ADR-008) — Cozy Brew ホスト完了 `{@ack-sbom-license-trace:s-adr-008-cozy-brew}`

正本の全項目: [ADR-008 § 未検証チェックリスト](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/decisions/008-spm-sbom-license-and-copyright.md#未検証チェックリスト-adr-更新トリガー-008-spm-sbom-license-and-copyrights-adr)。**2026-12-13:** 本ホストで実施可能な項目はすべて `[x]`。anchore 上流への fork マージのみ Acknowledgements リポジトリ側で未完了 (Cozy Brew は [dependency_updates.md](dependency_updates.md) で fork 運用を明記)。

* [x] **partial-1** 単体 histogram + `syft version` 記録 ([§ 記録スナップショット](#記録スナップショット-2026-12-11-ack-sbom-license-trace-s-h016)、fork 後は [§ A/B](#上流-syft-vs-fork--ack-成果物-ab-2026-12-13-cozy-ack-trace-s-h002))
* [x] `swift-syntax@602.0.0`: checkouts 直下に **ディレクトリなし** (Syft が lock/埋め込みメタから列挙)
* [x] Syft バージョン A/B (**1.18.0 / 1.20.0 / 1.57.2**): partial-1 **減少なし**、`licenseDeclared` 差分 **0**
* [x] `syft.extraArgs` / enrich で **partial-1** histogram (**2026-12-11**、[上表](#syftextraargs--cataloger-実験-2026-12-11-ack-sbom-license-trace-s-syft-extraargs-cataloger)) — **上流ではバケツ2不変**
* [x] **案 C** `packageOverrides` — **P8-07/08** ([下節](#p8受け入れ-packageoverrides-cozy-ack-trace-s-p8-packageoverrides))
* [x] **fork** Notice enrichment + **`tools.syftPath`** (Acknowledgements **v0.5.0**) — **バケツ2** MIT **4行** の License SPDX 化 ([§ A/B](#上流-syft-vs-fork--ack-成果物-ab-2026-12-13-cozy-ack-trace-s-h002))
* [x] **バケツ3** — fork 後も Notice `(unknown)` **15行**、代表 `swift-syntax@602.0.0` **不変** ([§ バケツ3・GPL Copyright 横断](#バケツ3gpl-copyright-横断-2026-12-13-ack-sbom-license-trace-s-gpl-copyright)) → **案 D / 案 C**
* [x] **GPL `copyrightText` ノイズ** — 再現・方針確定。**Notice 表分裂** は Acknowledgements **v0.5.1** で解消 ([§ 2026-12-14](#ack-v051--notice-表-focus-8-再生成-2026-12-14-ack-sbom-license-trace-s-ack-v0-notice-focus))。FSF + プレースホルダ文言は **backlog**

## P8受け入れ: `packageOverrides` `{@cozy-ack-trace:s-p8-packageoverrides}`

正本: [s2j-acknowledgements § P8](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/sbom-license-copyright-trace.md#sbom-trace-s-package-overrides-p8)。**2026-12-11実施** (`@s2j/acknowledgements` **v0.4.0**、上流 `syft` **v1.57.2**)。**2026-12-13:** fork Syft 有効時は `textual@0.5.0` は Syft が先に SPDX 化するため override は **0行パッチ** (上流のみでは **1行パッチ** — [§ A/B](#上流-syft-vs-fork--ack-成果物-ab-2026-12-13-cozy-ack-trace-s-h002))。

| 項目 | 内容 |
| --- | --- |
| **A** | npm 公開 **0.4.0** に `packageOverrides` あり。追加の `npm link` は不要 |
| **B** | `partial-1` / `ack:trace-sbom` で **`textual@0.5.0`** を pin。`checkouts/textual/LICENSE` → **MIT**、Copyright **`2024 Guille Gonzalez`** |
| **C** | [`ack.package-overrides.json`](../ack.package-overrides.json) (監査用断片) → [`ack.config.json`](../ack.config.json) の `pipeline.packageOverrides` に反映。`npm run ack:doctor` →1 **packageOverrides rules** |
| **D (P8-07)** | `generate --verbose` → `packageOverrides: patched 1 row(s) from 1/1 rule(s)`。Notice: `\| textual \| 0.5.0 \| MIT \| …` (従来 `(unknown)`) |
| **E (P8-08)** | 同一 generate (**Feluda ON**)。`sbom.spdx.json` の `licenseDeclared` **MIT**、`copyrightText` 監査値のまま |
| **F** | [Acknowledgements `test-results.md` Cozy Brew-packageOverrides-p807/p808](https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/test-results.md) |

`jq` で断片だけマージする例:

```bash
jq --slurpfile ov ack.package-overrides.json \
  '.pipeline.packageOverrides = $ov[0].pipeline.packageOverrides' \
  ack.config.json > ack.config.tmp.json && mv ack.config.tmp.json ack.config.json
```

運用: `npm run ack:generate` (通常) で overrides 込みの Notice を生成。`match.version` は SPM 更新後に **partial-1** で再 pin してください。