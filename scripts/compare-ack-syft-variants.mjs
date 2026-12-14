#!/usr/bin/env node
/**
 * 上流 Syft と fork Syft で生成した Acknowledgements / SBOM を比較する。
 *
 * 事前:
 *   1. fork — npm run ack:generate:intermediate
 *   2. 上流 — npx s2j-acknowledgements generate --config build/oss-notice/ack.config.upstream.json --keep-intermediate
 *      (本スクリプトの --write-upstream-config で overlay JSON を書き出せる)
 *
 *   node scripts/compare-ack-syft-variants.mjs
 *   node scripts/compare-ack-syft-variants.mjs --write-upstream-config
 */

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");

const FORK_ACK = path.join(ROOT, "CozyBrewApp/Resources/ACKNOWLEDGEMENTS.md");
const UP_ACK = path.join(ROOT, "build/oss-notice/ACKNOWLEDGEMENTS.upstream.md");
const BASE_CONFIG = path.join(ROOT, "ack.config.json");
const UP_CONFIG = path.join(ROOT, "build/oss-notice/ack.config.upstream.json");
const FORK_SBOM = path.join(ROOT, "build/oss-notice/sbom.spdx.json");
const UP_SBOM = path.join(ROOT, "build/oss-notice-upstream/sbom.spdx.json");
const FORK_P1 = path.join(ROOT, "build/oss-notice/sbom.partial-1.spdx.json");
const UP_P1 = path.join(ROOT, "build/oss-notice-upstream/sbom.partial-1.spdx.json");

function writeUpstreamConfig() {
  const base = JSON.parse(fs.readFileSync(BASE_CONFIG, "utf8"));
  const up = structuredClone(base);
  delete up.tools.syftPath;
  up.syft = { extraArgs: [] };
  up.workDir = "build/oss-notice-upstream";
  up.output = "build/oss-notice/ACKNOWLEDGEMENTS.upstream.md";
  fs.mkdirSync(path.dirname(UP_CONFIG), { recursive: true });
  fs.writeFileSync(UP_CONFIG, `${JSON.stringify(up, null, 2)}\n`, "utf8");
  console.log(`wrote ${path.relative(ROOT, UP_CONFIG)}`);
}

function extractComponentRows(markdown) {
  const body = markdown.split("## Licenses")[0] ?? markdown;
  const re = /^\| ([^|]+) \| ([^|]+) \| ([^|]+) \|/gm;
  const rows = [];
  let m;
  while ((m = re.exec(body)) !== null) {
    const name = m[1].trim();
    if (name === "Name") continue;
    rows.push({ name, version: m[2].trim(), license: m[3].trim() });
  }
  return rows;
}

function histogramSbom(sbomPath) {
  const doc = JSON.parse(fs.readFileSync(sbomPath, "utf8"));
  const pkgs = Array.isArray(doc.packages) ? doc.packages : [];
  const counts = new Map();
  for (const p of pkgs) {
    const s = (p.licenseDeclared ?? "").trim();
    const key = !s || s === "NOASSERTION" ? "missing_or_noassertion" : s;
    counts.set(key, (counts.get(key) ?? 0) + 1);
  }
  return {
    packageCount: pkgs.length,
    licenseDeclared: [...counts.entries()]
      .map(([key, count]) => ({ key, count }))
      .sort((a, b) => b.count - a.count),
  };
}

function countUnknownRows(rows) {
  return rows.filter((r) => r.license === "(unknown)").length;
}

function licenseDiff(upRows, forkRows) {
  const upMap = new Map(upRows.map((r) => [`${r.name}@${r.version}`, r]));
  const changed = [];
  for (const f of forkRows) {
    const u = upMap.get(`${f.name}@${f.version}`);
    if (!u || u.license === f.license) continue;
    changed.push({
      package: `${f.name}@${f.version}`,
      upstreamLicense: u.license,
      forkLicense: f.license,
    });
  }
  return changed;
}

function main() {
  if (process.argv.includes("--write-upstream-config")) {
    writeUpstreamConfig();
    return;
  }

  const missing = [];
  for (const p of [FORK_ACK, UP_ACK, FORK_SBOM, UP_SBOM, FORK_P1, UP_P1]) {
    if (!fs.existsSync(p)) missing.push(path.relative(ROOT, p));
  }
  if (missing.length) {
    console.error("error: 比較に必要なファイルがありません:\n" + missing.map((p) => `  - ${p}`).join("\n"));
    console.error("hint: node scripts/compare-ack-syft-variants.mjs --write-upstream-config");
    console.error("      npx s2j-acknowledgements generate --config build/oss-notice/ack.config.upstream.json");
    console.error("      npm run ack:generate:intermediate");
    process.exit(1);
  }

  const forkRows = extractComponentRows(fs.readFileSync(FORK_ACK, "utf8"));
  const upRows = extractComponentRows(fs.readFileSync(UP_ACK, "utf8"));

  const report = {
    host: "s2j-cozy-brew",
    forkAck: path.relative(ROOT, FORK_ACK),
    upstreamAck: path.relative(ROOT, UP_ACK),
    components: {
      rowCount: forkRows.length,
      licenseUnknown: { upstream: countUnknownRows(upRows), fork: countUnknownRows(forkRows) },
      licenseChanged: licenseDiff(upRows, forkRows),
    },
    sbomPartial1: { upstream: histogramSbom(UP_P1), fork: histogramSbom(FORK_P1) },
    sbomMerged: { upstream: histogramSbom(UP_SBOM), fork: histogramSbom(FORK_SBOM) },
  };

  console.log(JSON.stringify(report, null, 2));
}

main();