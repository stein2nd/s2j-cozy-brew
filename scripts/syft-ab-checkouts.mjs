#!/usr/bin/env node
/**
 * ADR-008: partial-1 (checkouts) だけを Syft バージョン A/B し、histogram と 3バケツを比較する。
 *
 *   npm run ack:generate:intermediate
 *   npm run ack:syft-ab-checkouts -- --scan   # PATH の syft + build/oss-notice/syft-ab/syft-* があれば追加
 *   npm run ack:syft-ab-checkouts             # 既存 SPDX JSON のみ集計・比較
 *
 * バイナリ取得例 (gitignore 配下):
 *   curl -fsSL -o /tmp/s.tgz https://github.com/anchore/syft/releases/download/v1.20.0/syft_1.20.0_darwin_arm64.tar.gz
 *   tar xzf /tmp/s.tgz -C build/oss-notice/syft-ab && mv build/oss-notice/syft-ab/syft build/oss-notice/syft-ab/syft-1.20.0
 */

import { execSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");
const WORK_DIR = path.join(ROOT, "build/oss-notice");
const PARTIAL_CHECKOUTS = path.join(WORK_DIR, "sbom.partial-1.spdx.json");
const SYFT_AB_DIR = path.join(WORK_DIR, "syft-ab");
const EXCLUDES = ["**/.github/**", "**/.git/**", "**/node_modules/**"];

function usage() {
  console.error(
    `Usage:\n` +
      `  node scripts/syft-ab-checkouts.mjs [--scan] [--syft /path/to/syft]...\n` +
      `  --scan: checkouts を再スキャン (未指定の --syft は PATH の syft と ${path.relative(ROOT, SYFT_AB_DIR)}/syft-*)\n`,
  );
  process.exit(2);
}

function parseArgs(argv) {
  let scan = false;
  const syftBins = [];
  for (let i = 2; i < argv.length; i++) {
    const a = argv[i];
    if (a === "--scan") scan = true;
    else if (a === "--syft") syftBins.push(argv[++i] ?? usage());
    else if (a === "-h" || a === "--help") usage();
    else usage();
  }
  return { scan, syftBins };
}

function licenseBucket(licenseDeclared) {
  if (licenseDeclared === undefined || licenseDeclared === null) {
    return "missing_or_noassertion";
  }
  const s = String(licenseDeclared).trim();
  if (!s || s === "NOASSERTION") return "missing_or_noassertion";
  return s;
}

function histogramRows(packages) {
  const counts = new Map();
  for (const pkg of packages) {
    const key = licenseBucket(pkg.licenseDeclared);
    counts.set(key, (counts.get(key) ?? 0) + 1);
  }
  return [...counts.entries()]
    .map(([key, count]) => ({ key, count }))
    .sort((a, b) => b.count - a.count);
}

function resolveCheckoutsDir(partialPath) {
  if (!fs.existsSync(partialPath)) {
    console.error(
      `error: ${path.relative(ROOT, partialPath)} がありません。\n` +
        `hint: npm run ack:generate:intermediate`,
    );
    process.exit(1);
  }
  const doc = JSON.parse(fs.readFileSync(partialPath, "utf8"));
  const packages = Array.isArray(doc.packages) ? doc.packages : [];
  const root = packages.find((p) => String(p.name).includes("SourcePackages/checkouts"));
  if (root?.name && fs.existsSync(root.name)) return root.name;
  if (process.env.CHECKOUTS_DIR && fs.existsSync(process.env.CHECKOUTS_DIR)) {
    return path.resolve(process.env.CHECKOUTS_DIR);
  }
  console.error(
    "error: checkouts パスを partial-1 から取れませんでした。CHECKOUTS_DIR を設定してください。",
  );
  process.exit(1);
}

function checkoutDirs(checkoutsPath) {
  return new Set(
    fs.readdirSync(checkoutsPath, { withFileTypes: true }).filter((d) => d.isDirectory()).map((d) => d.name),
  );
}

function resolveCheckoutDirName(packageName, dirs) {
  if (dirs.has(packageName)) return packageName;
  const base = String(packageName).split("/").pop();
  if (dirs.has(base)) return base;
  return null;
}

function hasLicenseFile(checkoutsPath, dirName) {
  const root = path.join(checkoutsPath, dirName);
  for (const f of ["LICENSE", "LICENSE.md", "LICENSE.txt", "COPYING"]) {
    if (fs.existsSync(path.join(root, f))) return true;
  }
  return false;
}

function analyzeSbom(sbomPath, checkoutsPath) {
  const packages = JSON.parse(fs.readFileSync(sbomPath, "utf8")).packages ?? [];
  const dirs = checkoutDirs(checkoutsPath);
  const realPackages = packages;

  let bucket2NoAssertion = 0;
  let bucket2Licensed = 0;
  let bucket3 = 0;
  const bucket2Targets = [];

  for (const p of realPackages) {
    if (String(p.name).includes("SourcePackages/checkouts")) continue;
    const dirName = resolveCheckoutDirName(p.name, dirs);
    const hasTree =
      dirName != null && fs.existsSync(path.join(checkoutsPath, dirName));
    const lic = licenseBucket(p.licenseDeclared);
    if (!hasTree) {
      bucket3++;
      continue;
    }
    if (lic === "missing_or_noassertion") {
      bucket2NoAssertion++;
      if (hasLicenseFile(checkoutsPath, dirName)) {
        bucket2Targets.push(`${p.name}@${p.versionInfo}`);
      }
    } else {
      bucket2Licensed++;
    }
  }

  return {
    sbomPath: path.relative(ROOT, sbomPath),
    packageCount: realPackages.length,
    licenseDeclared: histogramRows(realPackages),
    buckets: {
      treeWithLicenseFileStillNoAssertion: [...new Set(bucket2Targets)].sort(),
      treeNoAssertionRows: bucket2NoAssertion,
      treeLicensedRows: bucket2Licensed,
      treeAbsentRows: bucket3,
      checkoutDirCount: dirs.size,
    },
  };
}

function syftVersionLine(bin) {
  const out = execSync(`"${bin}" version`, { encoding: "utf8" });
  const m = out.match(/Version:\s*(\S+)/);
  return m?.[1] ?? out.trim();
}

function runScan(bin, checkoutsPath, version) {
  fs.mkdirSync(SYFT_AB_DIR, { recursive: true });
  const safe = String(version).match(/\d+\.\d+\.\d+/)?.[0] ?? version.replace(/[^\d.]/g, "");
  const out = path.join(SYFT_AB_DIR, `partial-1-v${safe}.spdx.json`);
  const args = [
    "scan",
    `dir:${checkoutsPath}`,
    "-o",
    `spdx-json=${out}`,
    "-q",
    ...EXCLUDES.flatMap((e) => ["--exclude", e]),
  ];
  execSync(`"${bin}" ${args.map(shellEscape).join(" ")}`, { stdio: "inherit" });
  return out;
}

function shellEscape(s) {
  if (/^[A-Za-z0-9_./:=+-]+$/.test(s)) return s;
  return `'${s.replace(/'/g, `'\\''`)}'`;
}

function discoverSyftBins(explicit) {
  if (explicit.length > 0) return explicit;
  const bins = [];
  try {
    execSync("command -v syft", { stdio: "ignore" });
    bins.push("syft");
  } catch {
    /* syft not in PATH */
  }
  if (fs.existsSync(SYFT_AB_DIR)) {
    for (const name of fs.readdirSync(SYFT_AB_DIR)) {
      if (name.startsWith("syft-") && !name.includes(".")) {
        bins.push(path.join(SYFT_AB_DIR, name));
      }
    }
  }
  return [...new Set(bins)];
}

function licenseMap(sbomPath) {
  const packages = JSON.parse(fs.readFileSync(sbomPath, "utf8")).packages ?? [];
  const m = new Map();
  for (const p of packages) {
    if (String(p.name).includes("SourcePackages/checkouts")) continue;
    m.set(`${p.name}@${p.versionInfo}`, p.licenseDeclared ?? null);
  }
  return m;
}

function compareLicenseMaps(maps) {
  const keys = new Set();
  for (const m of maps) for (const k of m.keys()) keys.add(k);
  const diffs = [];
  for (const k of [...keys].sort()) {
    const vals = maps.map((m) => m.get(k) ?? "(missing)");
    const first = vals[0];
    if (vals.some((v) => v !== first)) diffs.push({ package: k, licenses: vals });
  }
  return diffs;
}

function main() {
  const { scan, syftBins } = parseArgs(process.argv);
  const checkoutsPath = resolveCheckoutsDir(PARTIAL_CHECKOUTS);
  const spdxFiles = [];

  if (scan) {
    const bins = discoverSyftBins(syftBins);
    if (bins.length === 0) {
      console.error("error: スキャンする syft バイナリがありません (--syft または syft-ab/)");
      process.exit(1);
    }
    for (const bin of bins) {
      const ver = syftVersionLine(bin);
      console.error(`scan: syft ${ver} → partial-1-v${ver.replace(/[^\d.]/g, "")}.spdx.json`);
      spdxFiles.push(runScan(bin, checkoutsPath, ver));
    }
  } else {
    spdxFiles.push(PARTIAL_CHECKOUTS);
    if (fs.existsSync(SYFT_AB_DIR)) {
      for (const name of fs.readdirSync(SYFT_AB_DIR)) {
        if (name.startsWith("partial-1-v") && name.endsWith(".spdx.json")) {
          spdxFiles.push(path.join(SYFT_AB_DIR, name));
        }
      }
      for (const name of fs.readdirSync(SYFT_AB_DIR)) {
        if (name.includes("partial-1_syft") && name.endsWith(".spdx.json")) {
          spdxFiles.push(path.join(SYFT_AB_DIR, name));
        }
      }
    }
  }

  const uniqueFiles = [...new Set(spdxFiles)].filter((f) => fs.existsSync(f));
  const analyses = uniqueFiles.map((f) => analyzeSbom(f, checkoutsPath));
  const maps = uniqueFiles.map((f) => licenseMap(f));
  const diffs = compareLicenseMaps(maps);

  const report = {
    host: "s2j-cozy-brew",
    checkoutsPath,
    abNote:
      "バージョン A/B は partial-1 の licenseDeclared 比較。リリースノートで license 修正のある版 (例: 1.20.0) と下限付近 (1.18.0) を Ack 推奨と現行 (1.57.x) と比較する。",
    versions: analyses,
    licenseFieldDiffs: diffs.length,
    licenseFieldDiffSamples: diffs.slice(0, 10),
    identicalLicenseDeclared: diffs.length === 0,
  };

  console.log(JSON.stringify(report, null, 2));
}

main();