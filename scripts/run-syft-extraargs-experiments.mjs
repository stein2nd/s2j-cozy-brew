#!/usr/bin/env node
/**
 * ADR-008 partial-1: syft.extraArgs 相当の手動実験を走らせ、baseline との差分を JSON で出す。
 * 成果物: build/oss-notice/syft-ab/extraargs/ (gitignore)
 */

import { execFileSync, execSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");
const PARTIAL = path.join(ROOT, "build/oss-notice/sbom.partial-1.spdx.json");
const OUT_DIR = path.join(ROOT, "build/oss-notice/syft-ab/extraargs");
const EXCLUDES = ["**/.github/**", "**/.git/**", "**/node_modules/**"];

function checkoutsPath() {
  const packages = JSON.parse(fs.readFileSync(PARTIAL, "utf8")).packages ?? [];
  const root = packages.find((p) => String(p.name).includes("SourcePackages/checkouts"));
  if (!root?.name) throw new Error("partial-1 から checkouts パスを取得できません");
  return root.name;
}

function licenseBucket(ld) {
  const s = ld == null ? "" : String(ld).trim();
  if (!s || s === "NOASSERTION") return "missing_or_noassertion";
  return s;
}

function histogram(packages) {
  const m = new Map();
  for (const p of packages) {
    const k = licenseBucket(p.licenseDeclared);
    m.set(k, (m.get(k) ?? 0) + 1);
  }
  return [...m.entries()].map(([key, count]) => ({ key, count })).sort((a, b) => b.count - a.count);
}

function licenseMap(packages) {
  const m = new Map();
  for (const p of packages) {
    m.set(`${p.name}@${p.versionInfo}`, p.licenseDeclared ?? null);
  }
  return m;
}

function diffMaps(base, other) {
  const diffs = [];
  for (const [k, v] of base) {
    const o = other.get(k) ?? "(missing)";
    if (o !== v) diffs.push({ package: k, baseline: v, experiment: o });
  }
  for (const [k, o] of other) {
    if (!base.has(k)) diffs.push({ package: k, baseline: "(missing)", experiment: o });
  }
  return diffs.sort((a, b) => a.package.localeCompare(b.package));
}

function runScan(checkouts, label, extraArgv, envExtra) {
  fs.mkdirSync(OUT_DIR, { recursive: true });
  const out = path.join(OUT_DIR, `partial-1-${label}.spdx.json`);
  const args = ["scan", `dir:${checkouts}`, "-o", `spdx-json=${out}`, "-q"];
  for (const pattern of EXCLUDES) {
    args.push("--exclude", pattern);
  }
  args.push(...extraArgv);
  execFileSync("syft", args, {
    stdio: "inherit",
    env: { ...process.env, ...envExtra },
  });
  return out;
}

function syftVersion() {
  const out = execSync("syft version", { encoding: "utf8" });
  return out.match(/Version:\s*(\S+)/)?.[1] ?? out.trim();
}

const experiments = [
  { label: "baseline-explicit", extraArgs: [] },
  {
    label: "select-plus-file-content",
    extraArgs: ["--select-catalogers", "+file-content-cataloger"],
  },
  {
    label: "select-plus-binary-classifier",
    extraArgs: ["--select-catalogers", "+binary-classifier-cataloger"],
  },
  {
    label: "override-directory",
    extraArgs: ["--override-default-catalogers", "directory"],
  },
  { label: "enrich-all", extraArgs: ["--enrich", "all"] },
  {
    label: "enrich-javascript",
    extraArgs: ["--enrich", "javascript"],
  },
  {
    label: "select-swift-tag",
    extraArgs: ["--select-catalogers", "swift"],
  },
];

const main = () => {
  if (!fs.existsSync(PARTIAL)) {
    console.error("hint: npm run ack:generate:intermediate");
    throw new Error(`missing ${PARTIAL}`);
  }
  const checkouts = checkoutsPath();
  const basePackages = JSON.parse(fs.readFileSync(PARTIAL, "utf8")).packages ?? [];
  const baseMap = licenseMap(basePackages);

  experiments.push({
    label: "env-license-content-all",
    extraArgs: [],
    env: { SYFT_LICENSE_CONTENT: "all" },
  });

  const singleDirs = ["textual", "swift-concurrency-extras", "s2j-source-list"];
  const singles = [];
  for (const pkg of singleDirs) {
    const dir = path.join(checkouts, pkg);
    if (!fs.existsSync(dir)) continue;
    const out = path.join(OUT_DIR, `single-${pkg}.spdx.json`);
    execFileSync(
      "syft",
      ["scan", `dir:${dir}`, "-o", `spdx-json=${out}`, "-q"],
      { stdio: "inherit" },
    );
    const packages = JSON.parse(fs.readFileSync(out, "utf8")).packages ?? [];
    singles.push({
      dir: pkg,
      packages: packages.map((p) => ({
        name: p.name,
        versionInfo: p.versionInfo,
        licenseDeclared: p.licenseDeclared ?? null,
      })),
    });
  }

  const results = [];
  for (const exp of experiments) {
    let out;
    let error;
    try {
      out = runScan(checkouts, exp.label, exp.extraArgs ?? [], exp.env ?? {});
    } catch (e) {
      error = e instanceof Error ? e.message : String(e);
      results.push({
        label: exp.label,
        extraArgs: exp.extraArgs ?? [],
        env: exp.env ?? null,
        error,
      });
      continue;
    }
    const packages = JSON.parse(fs.readFileSync(out, "utf8")).packages ?? [];
    const diffs = diffMaps(baseMap, licenseMap(packages));
    results.push({
      label: exp.label,
      extraArgs: exp.extraArgs ?? [],
      env: exp.env ?? null,
      sbomPath: path.relative(ROOT, out),
      packageCount: packages.length,
      licenseDeclared: histogram(packages),
      licenseFieldDiffs: diffs.length,
      licenseFieldDiffSamples: diffs.slice(0, 8),
    });
  }

  const report = {
    syftVersion: syftVersion(),
    host: "s2j-cozy-brew",
    checkoutsPath: checkouts,
    baseline: path.relative(ROOT, PARTIAL),
    baselineHistogram: histogram(basePackages),
    note:
      "Ack syft.extraArgs は runSyftScan の末尾にそのまま付く。効果は partial-1 の licenseDeclared で判定。",
    experiments: results,
    singleCheckoutDirs: singles,
  };

  const reportPath = path.join(OUT_DIR, "extraargs-report.json");
  fs.writeFileSync(reportPath, JSON.stringify(report, null, 2));
  console.log(JSON.stringify(report, null, 2));
};

main();