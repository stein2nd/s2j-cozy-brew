#!/usr/bin/env node
/**
 * ack:generate 後の SPDX SBOM から、Notice 表の License/Copyright の正本を追う。
 * 手順の正本: https://github.com/stein2nd/s2j-acknowledgements/blob/main/docs/sbom-license-copyright-trace.md
 *
 *   npm run ack:generate:intermediate   # 先に SBOM を残す
 *   node scripts/trace-ack-sbom.mjs --histogram
 *   node scripts/trace-ack-sbom.mjs --partials
 *   node scripts/trace-ack-sbom.mjs swift-syntax --version 602.0.0
 */

import { execSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");
const WORK_DIR = path.join(ROOT, "build/oss-notice");
const DEFAULT_SBOM = path.join(WORK_DIR, "sbom.spdx.json");
const PARTIAL_APP = path.join(WORK_DIR, "sbom.partial-0.spdx.json");
const PARTIAL_CHECKOUTS = path.join(WORK_DIR, "sbom.partial-1.spdx.json");

function usage() {
  console.error(
    `Usage:\n` +
      `  node scripts/trace-ack-sbom.mjs [--sbom path] --histogram\n` +
      `  node scripts/trace-ack-sbom.mjs --partials\n` +
      `  node scripts/trace-ack-sbom.mjs [--sbom path] <package-name> [--version x.y.z]`,
  );
  process.exit(2);
}

function parseArgs(argv) {
  let sbomPath = DEFAULT_SBOM;
  let histogram = false;
  let partials = false;
  let name = "";
  let version;
  for (let i = 2; i < argv.length; i++) {
    const a = argv[i];
    if (a === "--histogram") histogram = true;
    else if (a === "--partials") partials = true;
    else if (a === "--sbom") {
      sbomPath = path.resolve(ROOT, argv[++i] ?? "");
    } else if (a === "--version") {
      version = argv[++i];
    } else if (a === "-h" || a === "--help") usage();
    else if (!name) name = a;
    else usage();
  }
  return { sbomPath, histogram, partials, name, version };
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

function syftVersionLine() {
  try {
    const out = execSync("syft version", { encoding: "utf8", stdio: ["ignore", "pipe", "pipe"] });
    const m = out.match(/Version:\s*(\S+)/);
    return m?.[1] ?? out.trim().split("\n")[0];
  } catch {
    return "(syft not in PATH)";
  }
}

function summarizePartial(label, sbomPath) {
  const { packages } = loadSbom(sbomPath);
  return {
    label,
    path: path.relative(ROOT, sbomPath),
    packageCount: packages.length,
    licenseDeclared: histogramRows(packages),
  };
}

function printPartialsReport() {
  const report = {
    syftVersion: syftVersionLine(),
    host: "s2j-cozy-brew",
    partials: [
      summarizePartial("Release .app (partial-0)", PARTIAL_APP),
      summarizePartial("SourcePackages/checkouts (partial-1)", PARTIAL_CHECKOUTS),
      summarizePartial("merged after prepareSpdxFile (+ Feluda 済み sbom.spdx.json)", DEFAULT_SBOM),
    ],
    note:
      "partial-0/1 は Syft 生出力。sbom.spdx.json は prepareSpdxFile + Feluda 後。ADR-008 cataloger 検証の手順1",
  };
  console.log(JSON.stringify(report, null, 2));
}

function loadSbom(sbomPath) {
  if (!fs.existsSync(sbomPath)) {
    console.error(
      `error: SBOM がありません: ${path.relative(ROOT, sbomPath)}\n` +
        `hint: npm run ack:generate:intermediate`,
    );
    process.exit(1);
  }
  const doc = JSON.parse(fs.readFileSync(sbomPath, "utf8"));
  const packages = Array.isArray(doc.packages) ? doc.packages : [];
  return { doc, packages };
}

function licenseBucket(licenseDeclared) {
  if (licenseDeclared === undefined || licenseDeclared === null) {
    return "missing_or_noassertion";
  }
  const s = String(licenseDeclared).trim();
  if (!s || s === "NOASSERTION") return "missing_or_noassertion";
  return s;
}

function printHistogram(packages) {
  const counts = new Map();
  for (const pkg of packages) {
    const key = licenseBucket(pkg.licenseDeclared);
    counts.set(key, (counts.get(key) ?? 0) + 1);
  }
  const rows = [...counts.entries()]
    .map(([key, count]) => ({ key, count }))
    .sort((a, b) => b.count - a.count);
  console.log(JSON.stringify(rows, null, 2));
}

function printPackage(packages, name, version) {
  const matches = packages.filter((p) => {
    if (p.name !== name) return false;
    if (version !== undefined && p.versionInfo !== version) return false;
    return true;
  });
  if (matches.length === 0) {
    console.error(`error: packages[] に ${name}${version ? `@${version}` : ""} がありません`);
    process.exit(1);
  }
  for (const p of matches) {
    console.log(
      JSON.stringify(
        {
          name: p.name,
          versionInfo: p.versionInfo,
          licenseDeclared: p.licenseDeclared ?? null,
          licenseConcluded: p.licenseConcluded ?? null,
          copyrightText: p.copyrightText ?? null,
          externalRefs: p.externalRefs,
        },
        null,
        2,
      ),
    );
  }
}

function main() {
  const args = parseArgs(process.argv);
  if (args.partials) {
    printPartialsReport();
    return;
  }
  const { packages } = loadSbom(args.sbomPath);
  if (args.histogram) {
    printHistogram(packages);
    return;
  }
  if (!args.name) usage();
  printPackage(packages, args.name, args.version);
}

main();