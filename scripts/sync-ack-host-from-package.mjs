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
  const xcodeProduct = ack.xcode?.productName?.trim();
  const xcodeStem = xcodeProduct?.endsWith(".app")
    ? xcodeProduct.slice(0, -4)
    : xcodeProduct;
  const hostNames = [
    noticeProductName,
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
    primaryHostName: noticeProductName ?? "S2J Cozy Brew",
  };
}

function isHostRow(name, hostNames) {
  const trimmed = name.trim();
  return hostNames.some((h) => h === trimmed);
}

function patchComponentsTable(markdown, meta) {
  const lines = markdown.split("\n");
  let inComponents = false;
  let changed = false;
  let mismatch = false;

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
    if (meta.license && !currentLicense) {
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

function main() {
  const args = parseArgs(process.argv);
  const meta = loadHostMetadata(DEFAULT_PACKAGE, args.configPath);
  meta.check = args.check;

  if (!fs.existsSync(meta.outputPath)) {
    console.error(`error: acknowledgements 出力がありません: ${meta.outputPath}`);
    process.exit(1);
  }

  const before = fs.readFileSync(meta.outputPath, "utf8");
  const result = patchComponentsTable(before, meta);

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

  if (result.changed) {
    fs.writeFileSync(meta.outputPath, result.markdown, "utf8");
    console.log(
      `info: ${path.relative(ROOT, meta.outputPath)} — host Components row → version ${meta.version}${
        meta.license ? `, license ${meta.license}` : ""
      }`,
    );
  }
}

main();