#!/usr/bin/env node
/**
 * Xcode の `path:` SPM 依存は SourcePackages/checkouts に複製されない。
 * Syft の `dir:…/checkouts` スキャンは **symlink 直下を辿らない**ため、checkouts 配下へ
 * rsync で実ディレクトリをミラーする (`ack:generate` の直前・Release ビルド後を想定)。
 *
 *   node scripts/link-spm-path-packages-for-ack.mjs
 *   node scripts/link-spm-path-packages-for-ack.mjs --dry-run
 */

import { spawnSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");

/** Ack / Syft に不要な巨大ツリー (.build / build / node_modules 等) を除外 */
const RSYNC_EXCLUDES = [
  ".git",
  ".build",
  "build",
  "node_modules",
  "DerivedData",
  ".swiftpm",
  ".cursor",
  ".vscode",
];

function usage() {
  console.error("Usage: node scripts/link-spm-path-packages-for-ack.mjs [--dry-run] [--config ack.config.json]");
  process.exit(2);
}

function parseArgs(argv) {
  let dryRun = false;
  let configPath = path.join(ROOT, "ack.config.json");
  for (let i = 2; i < argv.length; i++) {
    const a = argv[i];
    if (a === "--dry-run") dryRun = true;
    else if (a === "--config") {
      configPath = path.resolve(ROOT, argv[++i] ?? "");
      if (!configPath) usage();
    } else if (a === "-h" || a === "--help") usage();
    else usage();
  }
  return { dryRun, configPath };
}

/** @returns {{ name: string, path: string }[]} */
function parsePathPackagesFromProjectYml(projectYmlPath) {
  const text = fs.readFileSync(projectYmlPath, "utf8");
  const lines = text.split("\n");
  let inPackages = false;
  /** @type {string | null} */
  let current = null;
  /** @type {{ name: string, path: string }[]} */
  const out = [];
  for (const line of lines) {
    if (/^packages:\s*$/.test(line)) {
      inPackages = true;
      continue;
    }
    if (inPackages && /^[a-zA-Z].+:/.test(line) && !line.startsWith("  ")) {
      break;
    }
    if (!inPackages) continue;
    const pkg = line.match(/^ {2}([\w-]+):\s*$/);
    if (pkg) {
      current = pkg[1];
      continue;
    }
    const rel = line.match(/^ {4}path:\s*(.+)\s*$/);
    if (rel && current) {
      out.push({ name: current, path: rel[1].replace(/^["']|["']$/g, "") });
      current = null;
    }
  }
  return out;
}

function spmCheckoutsFromAckConfig(configPath) {
  const raw = JSON.parse(fs.readFileSync(configPath, "utf8"));
  const appPath = raw?.xcode?.appPath;
  if (typeof appPath !== "string" || !appPath.endsWith(".app")) {
    throw new Error(`ack.config.json の xcode.appPath が未設定です: ${configPath}`);
  }
  const absApp = path.resolve(ROOT, appPath);
  const derivedRoot = path.resolve(absApp, "..", "..", "..", "..");
  return path.join(derivedRoot, "SourcePackages", "checkouts");
}

function removeCheckoutEntry(dest, dryRun) {
  if (!fs.existsSync(dest)) return;
  const st = fs.lstatSync(dest);
  if (dryRun) {
    console.log(`would remove ${dest} (${st.isSymbolicLink() ? "symlink" : "directory"})`);
    return;
  }
  if (st.isSymbolicLink()) {
    fs.unlinkSync(dest);
  } else {
    fs.rmSync(dest, { recursive: true, force: true });
  }
}

function mirrorPathPackage(src, dest, dryRun) {
  if (!fs.existsSync(src)) {
    console.warn(`skip: path パッケージが存在しません: ${src}`);
    return;
  }
  const srcSlash = src.endsWith(path.sep) ? src : `${src}${path.sep}`;
  const args = ["-a", "--delete", ...RSYNC_EXCLUDES.flatMap((e) => ["--exclude", e])];
  if (dryRun) {
    removeCheckoutEntry(dest, true);
    console.log(`would rsync mirror ${path.basename(dest)} ← ${src}`);
    return;
  }
  removeCheckoutEntry(dest, false);
  fs.mkdirSync(dest, { recursive: true });
  args.push(srcSlash, dest);

  const r = spawnSync("rsync", args, { stdio: "inherit" });
  if (r.status !== 0) {
    throw new Error(`rsync failed (${r.status ?? "signal"}) for ${src}`);
  }
  console.log(`mirrored ${path.basename(dest)} ← ${src}`);
}

function main() {
  const { dryRun, configPath } = parseArgs(process.argv);
  const projectYml = path.join(ROOT, "project.yml");
  if (!fs.existsSync(projectYml)) {
    throw new Error(`project.yml がありません: ${projectYml}`);
  }

  const pathPkgs = parsePathPackagesFromProjectYml(projectYml);
  if (pathPkgs.length === 0) {
    return;
  }

  const checkoutsDir = spmCheckoutsFromAckConfig(configPath);
  if (!fs.existsSync(checkoutsDir)) {
    console.warn(
      `warn: checkouts がありません (${checkoutsDir})。先に npm run build:release:clean を実行してください。`,
    );
    return;
  }

  for (const { name, path: rel } of pathPkgs) {
    const target = path.resolve(ROOT, rel);
    const dest = path.join(checkoutsDir, name);
    mirrorPathPackage(target, dest, dryRun);
  }
}

try {
  main();
} catch (err) {
  console.error(err instanceof Error ? err.message : err);
  process.exit(1);
}