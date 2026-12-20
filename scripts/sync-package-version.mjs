#!/usr/bin/env node
/**
 * ライブラリ向け: package.json の version (と任意の buildNumber) を project.yml 全ターゲットの
 * MARKETING_VERSION / CURRENT_PROJECT_VERSION に反映する。
 *
 *   node scripts/sync-package-version.mjs
 *   node scripts/sync-package-version.mjs --check
 *   node scripts/sync-package-version.mjs --bump-build
 *
 * npm: version:sync / version:check / version:bump-build (macOS アプリは sync-app-version.mjs を使用)
 *
 * package-lock.json のルート版も package.json の version に追随 (Syft / Ack)。
 */

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { syncPackageLockVersion } from "./sync-package-lock-version.mjs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");

const PATHS = {
  packageJson: path.join(ROOT, "package.json"),
  projectYml: path.join(ROOT, "project.yml"),
};

function loadPackage() {
  const pkg = JSON.parse(fs.readFileSync(PATHS.packageJson, "utf8"));
  const version = pkg.version;
  if (!version || typeof version !== "string") {
    throw new Error("package.json に version がありません");
  }
  if (!/^\d+\.\d+\.\d+(-[\w.]+)?$/.test(version)) {
    throw new Error(`package.json version の形式が不正です: ${version}`);
  }
  let build = "1";
  if (pkg.buildNumber !== undefined && pkg.buildNumber !== null && pkg.buildNumber !== "") {
    build = String(pkg.buildNumber);
    if (!/^\d+$/.test(build)) {
      throw new Error(`buildNumber は非負の整数にしてください: ${build}`);
    }
  }
  return { version, build, pkgName: pkg.name ?? path.basename(ROOT) };
}

function syncProjectYml({ version, build }) {
  let yml = fs.readFileSync(PATHS.projectYml, "utf8");
  if (!/^name:/m.test(yml)) {
    throw new Error("project.yml がありません");
  }
  const next = yml
    .replace(/MARKETING_VERSION: "[^"]*"/g, `MARKETING_VERSION: "${version}"`)
    .replace(/CURRENT_PROJECT_VERSION: "[^"]*"/g, `CURRENT_PROJECT_VERSION: "${build}"`);
  return next;
}

function readYmlVersions() {
  const yml = fs.readFileSync(PATHS.projectYml, "utf8");
  const marketing = [...yml.matchAll(/MARKETING_VERSION: "([^"]+)"/g)].map((m) => m[1]);
  const builds = [...yml.matchAll(/CURRENT_PROJECT_VERSION: "([^"]+)"/g)].map((m) => m[1]);
  return { marketing, builds };
}

function isInSync({ version, build }) {
  const { marketing, builds } = readYmlVersions();
  if (marketing.length === 0) {
    throw new Error("project.yml に MARKETING_VERSION がありません");
  }
  return marketing.every((v) => v === version) && builds.every((b) => b === build);
}

function bumpBuildNumberInPackageJson() {
  const raw = fs.readFileSync(PATHS.packageJson, "utf8");
  const pkg = JSON.parse(raw);
  const current = pkg.buildNumber ?? 0;
  const next = Number(current) + 1;
  if (!Number.isFinite(next) || next < 1 || !Number.isInteger(next)) {
    throw new Error(`buildNumber をインクリメントできません: ${current}`);
  }
  pkg.buildNumber = next;
  fs.writeFileSync(PATHS.packageJson, `${JSON.stringify(pkg, null, 2)}\n`);
  console.log(`buildNumber: ${current} → ${next}`);
}

function main() {
  const checkOnly = process.argv.includes("--check");
  const bumpBuild = process.argv.includes("--bump-build");

  if (bumpBuild && checkOnly) {
    throw new Error("--bump-build と --check は同時に指定できません");
  }
  if (bumpBuild) {
    bumpBuildNumberInPackageJson();
  }

  const { version, build, pkgName } = loadPackage();

  if (checkOnly) {
    if (!isInSync({ version, build })) {
      console.error(
        `version:check 失敗: package.json は ${version} (build ${build}) ですが、project.yml の MARKETING_VERSION / CURRENT_PROJECT_VERSION が未同期です。npm run version:sync を実行してください。`,
      );
      process.exit(1);
    }
    console.log(`OK: ${pkgName} ${version} (build ${build}) ↔ project.yml`);
    syncPackageLockVersion(ROOT, version, { checkOnly: true });
    return;
  }

  const nextYml = syncProjectYml({ version, build });
  const changed = nextYml !== fs.readFileSync(PATHS.projectYml, "utf8");
  if (changed) {
    fs.writeFileSync(PATHS.projectYml, nextYml);
    console.log(`Updated: MARKETING_VERSION=${version}, CURRENT_PROJECT_VERSION=${build} (全ターゲット)`);
  } else if (isInSync({ version, build })) {
    console.log(`Already synced: ${pkgName} ${version} (build ${build})`);
  } else {
    fs.writeFileSync(PATHS.projectYml, nextYml);
    console.log(`Synced: ${pkgName} ${version} (build ${build})`);
  }

  syncPackageLockVersion(ROOT, version);
}

main();