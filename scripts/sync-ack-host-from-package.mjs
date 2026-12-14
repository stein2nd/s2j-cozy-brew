#!/usr/bin/env node
/**
 * ACKNOWLEDGEMENTS.md の Components 表にあるホスト製品の Version（と空なら License）を
 * package.json に合わせる。Syft は Release .app の CFBundleShortVersionString を読むため、
 * ack:generate の直後に実行する（バージョン番号の正本は package.json）。
 *
 *   node scripts/sync-ack-host-from-package.mjs
 *   node scripts/sync-ack-host-from-package.mjs --check
 */

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");

const DEFAULT_CONFIG = path.join(ROOT, "ack.config.json");
const DEFAULT_PACKAGE = path.join(ROOT, "package.json");

function usage() {
  console.error(`Usage: node scripts/sync-ack-host-from-package.mjs [--check] [--config path]`);
  process.exit(2);
}

function parseArgs(argv) {
  let check = false;
  let configPath = DEFAULT_CONFIG;
  for (let i = 2; i < argv.length; i++) {
    const a = argv[i];
    if (a === "--check") check = true;
    else if (a === "--config") {
      configPath = argv[++i];
      if (!configPath) usage();
      configPath = path.resolve(ROOT, configPath);
    } else if (a === "-h" || a === "--help") usage();
    else usage();
  }
  return { check, configPath };
}

function normalizePackageJsonLicense(license) {
  if (typeof license === "string") return license.trim() || undefined;
  if (license !== null && typeof license === "object" && "type" in license) {
    const type = license.type;
    if (typeof type === "string") return type.trim() || undefined;
  }
  return undefined;
}

function isWeakComponentVersion(version) {
  const s = (version ?? "").trim().toUpperCase();
  return !s || s === "UNKNOWN" || s === "(UNKNOWN)" || s === "NOASSERTION";
}

/** Best-effort: XcodeGen `project.yml` の application ターゲット `CFBundleDisplayName`. */
function readXcodegenDisplayName(projectYmlPath, scheme) {
  if (!fs.existsSync(projectYmlPath)) return undefined;
  const text = fs.readFileSync(projectYmlPath, "utf8");
  const targetKey = scheme?.trim() || "CozyBrewApp";
  const blockRe = new RegExp(
    `^\\s{2}${targetKey.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")}:\\s*\\n([\\s\\S]*?)(?=^\\s{2}[A-Za-z0-9_-]+:\\s*$|^\\S|\\Z)`,
    "m",
  );
  const block = text.match(blockRe)?.[1] ?? text;
  const m = block.match(/^\s+CFBundleDisplayName:\s*(.+)\s*$/m);
  const raw = m?.[1]?.trim();
  if (!raw) return undefined;
  return raw.replace(/^["']|["']$/g, "");
}

function loadHostMetadata(packagePath, ackConfigPath) {
  const pkg = JSON.parse(fs.readFileSync(packagePath, "utf8"));
  const version = pkg.version;
  if (!version || typeof version !== "string") {
    throw new Error("package.json に version がありません");
  }
  const license = normalizePackageJsonLicense(pkg.license);
  const ack = JSON.parse(fs.readFileSync(ackConfigPath, "utf8"));
  const outputRel = ack.output;
  if (!outputRel || typeof outputRel !== "string") {
    throw new Error(`${ackConfigPath} に output がありません`);
  }
  const noticeProductName = ack.pipeline?.noticeProductName?.trim();
  const ref = ack.pipeline?.noticeProductNameRef;
  const displayFromProject =
    ref?.from === "xcodegen-display-name"
      ? readXcodegenDisplayName(
          path.join(ROOT, "project.yml"),
          ack.xcode?.scheme?.trim(),
        )
      : undefined;
  const xcodeProduct = ack.xcode?.productName?.trim();
  const xcodeStem = xcodeProduct?.endsWith(".app")
    ? xcodeProduct.slice(0, -4)
    : xcodeProduct;
  const hostNames = [
    noticeProductName,
    displayFromProject,
    "S2J Cozy Brew",
    xcodeStem,
    "CozyBrewApp",
  ].filter(Boolean);
  const uniqueHostNames = [...new Set(hostNames)];
  return {
    version,
    license,
    outputPath: path.join(ROOT, outputRel),
    hostNames: uniqueHostNames,
    primaryHostName:
      noticeProductName ?? displayFromProject ?? "S2J Cozy Brew",
  };
}

function isHostRow(name, hostNames) {
  const trimmed = name.trim();
  return hostNames.some((h) => h === trimmed);
}

function dedupeHostComponentRows(lines, meta) {
  let inComponents = false;
  const hostRowIndices = [];

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    if (line.startsWith("## Components")) {
      inComponents = true;
      continue;
    }
    if (inComponents && line.startsWith("## ")) break;
    if (!inComponents || !line.startsWith("|") || line.includes("---")) continue;

    const parts = line.split("|");
    if (parts.length < 6) continue;
    const name = parts[1]?.trim() ?? "";
    if (!isHostRow(name, meta.hostNames)) continue;
    hostRowIndices.push(i);
  }

  if (hostRowIndices.length <= 1) return { lines, removed: 0 };

  const scored = hostRowIndices.map((i) => {
    const parts = lines[i].split("|");
    const version = parts[2]?.trim() ?? "";
    return { i, weak: isWeakComponentVersion(version) };
  });
  const keep =
    scored.find((r) => !r.weak)?.i ?? scored[0]?.i;
  if (keep === undefined) return { lines, removed: 0 };

  const drop = new Set(hostRowIndices.filter((i) => i !== keep));
  const next = lines.filter((_, idx) => !drop.has(idx));
  return { lines: next, removed: drop.size };
}

function patchComponentsTable(markdown, meta) {
  let lines = markdown.split("\n");
  let changed = false;
  let mismatch = false;

  const deduped = dedupeHostComponentRows(lines, meta);
  if (deduped.removed > 0 && !meta.check) {
    lines = deduped.lines;
    changed = true;
  }

  let inComponents = false;

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    if (line.startsWith("## Components")) {
      inComponents = true;
      continue;
    }
    if (inComponents && line.startsWith("## ")) break;
    if (!inComponents || !line.startsWith("|")) continue;
    if (line.includes("---")) continue;

    const parts = line.split("|");
    if (parts.length < 6) continue;
    const name = parts[1]?.trim() ?? "";
    if (!isHostRow(name, meta.hostNames)) continue;

    const currentVersion = parts[2]?.trim() ?? "";
    const currentLicense = parts[3]?.trim() ?? "";

    if (currentVersion !== meta.version) {
      mismatch = true;
      if (!meta.check) {
        parts[2] = ` ${meta.version} `;
        changed = true;
      }
    }
    if (meta.license && ( !currentLicense || currentLicense === "(unknown)" )) {
      mismatch = true;
      if (!meta.check) {
        parts[3] = ` ${meta.license} `;
        changed = true;
      }
    }

    if (!meta.check) {
      lines[i] = parts.join("|");
    }
    break;
  }

  if (meta.check && mismatch) {
    return { ok: false, markdown, changed: false };
  }
  if (!changed) {
    return { ok: true, markdown, changed: false };
  }
  return { ok: true, markdown: lines.join("\n"), changed: true };
}

function scrubDuplicateHostInLicenses(markdown, primaryHostName, version) {
  if (!primaryHostName || !version) return markdown;
  const weak = `${primaryHostName} UNKNOWN`;
  const strong = `${primaryHostName} ${version}`;
  return markdown.split(weak).join(strong).replace(`${strong}, ${strong}`, strong);
}

function main() {
  const args = parseArgs(process.argv);
  const meta = loadHostMetadata(DEFAULT_PACKAGE, args.configPath);
  meta.check = args.check;

  if (!fs.existsSync(meta.outputPath)) {
    console.error(`error: acknowledgements 出力がありません: ${meta.outputPath}`);
    process.exit(1);
  }

  const before = fs.readFileSync(meta.outputPath, "utf8");
  const scrubbed = scrubDuplicateHostInLicenses(
    before,
    meta.primaryHostName,
    meta.version,
  );
  const result = patchComponentsTable(scrubbed, meta);
  const after = result.markdown;
  const changed = before !== after;

  if (args.check) {
    if (!result.ok) {
      console.error(
        `error: ${path.relative(ROOT, meta.outputPath)} のホスト行が package.json (${meta.version}) と一致しません`,
      );
      process.exit(1);
    }
    console.log(`OK: host row matches package.json version ${meta.version}`);
    return;
  }

  if (changed) {
    fs.writeFileSync(meta.outputPath, after, "utf8");
    console.log(
      `info: ${path.relative(ROOT, meta.outputPath)} — host Components row → version ${meta.version}${
        meta.license ? `, license ${meta.license}` : ""
      }`,
    );
  }
}

main();