#!/usr/bin/env node
/**
 * package.json の version を package-lock.json のルート版に追随させる (Syft / Ack 向け)。
 * lockfile v2/v3: トップレベル `version` と `packages[""].version` のみ更新 (依存ツリーは触らない)。
 *
 *   node scripts/sync-package-lock-version.mjs --check
 *   node scripts/sync-package-lock-version.mjs
 *
 * sync-app-version.mjs / sync-package-version.mjs から import してもよい。
 */

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));

/**
 * @param {string} [root] リポジトリルート
 * @returns {{ skipped: true, reason: string } | { skipped: false, lockPath: string, lockVersion: string | undefined, packagesRootVersion: string | undefined }}
 */
export function readPackageLockState(root) {
  const lockPath = path.join(root, "package-lock.json");
  if (!fs.existsSync(lockPath)) {
    return { skipped: true, reason: "package-lock.json なし" };
  }

  const lock = JSON.parse(fs.readFileSync(lockPath, "utf8"));
  const lockVersion = typeof lock.version === "string" ? lock.version : undefined;
  const packagesRootVersion =
    lock.packages && lock.packages[""] && typeof lock.packages[""].version === "string"
      ? lock.packages[""].version
      : undefined;

  return { skipped: false, lockPath, lockVersion, packagesRootVersion };
}

/**
 * @param {string} expectedVersion package.json の version
 * @param {Exclude<ReturnType<typeof readPackageLockState>, { skipped: true }>} state
 */
export function isPackageLockInSync(expectedVersion, state) {
  const mismatches = [];
  if (state.lockVersion !== expectedVersion) {
    mismatches.push(`ルート version=${state.lockVersion ?? "(なし)"}`);
  }
  if (state.packagesRootVersion !== undefined && state.packagesRootVersion !== expectedVersion) {
    mismatches.push(`packages[""].version=${state.packagesRootVersion}`);
  }
  return mismatches.length === 0 ? { ok: true } : { ok: false, detail: mismatches.join(", ") };
}

/**
 * @param {string} root
 * @param {string} expectedVersion
 * @param {{ checkOnly?: boolean }} [opts]
 * @returns {{ skipped: true } | { skipped: false, changed: boolean }}
 */
export function syncPackageLockVersion(root, expectedVersion, opts = {}) {
  const { checkOnly = false } = opts;
  const state = readPackageLockState(root);
  if (state.skipped) {
    return { skipped: true };
  }

  const sync = isPackageLockInSync(expectedVersion, state);
  if (sync.ok) {
    if (!checkOnly) {
      return { skipped: false, changed: false };
    }
    return { skipped: false, changed: false };
  }

  if (checkOnly) {
    console.error(
      `version:check 失敗: package.json は ${expectedVersion} ですが、package-lock.json が未同期 (${sync.detail})。npm run version:sync を実行してください。`,
    );
    process.exit(1);
  }

  const raw = fs.readFileSync(state.lockPath, "utf8");
  const lock = JSON.parse(raw);
  lock.version = expectedVersion;
  if (lock.packages && Object.prototype.hasOwnProperty.call(lock.packages, "")) {
    lock.packages[""].version = expectedVersion;
  }
  fs.writeFileSync(state.lockPath, `${JSON.stringify(lock, null, 2)}\n`);
  console.log(`Updated: package-lock.json ルート版 → ${expectedVersion}`);
  return { skipped: false, changed: true };
}

function loadPackageVersion(root) {
  const pkg = JSON.parse(fs.readFileSync(path.join(root, "package.json"), "utf8"));
  const version = pkg.version;
  if (!version || typeof version !== "string") {
    throw new Error("package.json に version がありません");
  }
  return version;
}

function main() {
  const root = path.resolve(__dirname, "..");
  const checkOnly = process.argv.includes("--check");
  const version = loadPackageVersion(root);
  const state = readPackageLockState(root);
  if (state.skipped) {
    console.log(`skip: ${state.reason}`);
    return;
  }

  if (checkOnly) {
    const sync = isPackageLockInSync(version, state);
    if (!sync.ok) {
      console.error(
        `version:check 失敗: package.json ${version} ↔ package-lock (${sync.detail})。npm run version:sync を実行してください。`,
      );
      process.exit(1);
    }
    console.log(`OK: package.json ${version} ↔ package-lock.json`);
    return;
  }

  const result = syncPackageLockVersion(root, version, { checkOnly: false });
  if (!result.skipped && !result.changed) {
    console.log(`Already synced: package-lock.json ${version}`);
  }
}

const isCli =
  process.argv[1] &&
  pathToFileURL(path.resolve(process.argv[1])).href === pathToFileURL(fileURLToPath(import.meta.url)).href;

if (isCli) {
  main();
}