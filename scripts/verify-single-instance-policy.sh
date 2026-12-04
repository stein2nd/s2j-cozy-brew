#!/usr/bin/env bash
# メインウィンドウ単一化と重複プロセス抑制 (Info.plist / App エントリ) のソース契約を確認する。
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT"

APP_SWIFT="CozyBrewApp/CozyBrewApp.swift"
GUARD_SWIFT="CozyBrewApp/SingleInstanceLaunchGuard.swift"
INFO_PLIST="CozyBrewApp/Info.plist"
PROJECT_YML="project.yml"

require_file() {
  if [[ ! -f "$1" ]]; then
    echo "ERROR: missing $1"
    exit 1
  fi
}

require_file "$APP_SWIFT"
require_file "$GUARD_SWIFT"
require_file "$INFO_PLIST"
require_file "$PROJECT_YML"

grep -q 'LSMultipleInstancesProhibited' "$INFO_PLIST" || {
  echo "ERROR: LSMultipleInstancesProhibited missing in $INFO_PLIST"
  exit 1
}
grep -A1 'LSMultipleInstancesProhibited' "$INFO_PLIST" | grep -q 'true' || {
  echo "ERROR: LSMultipleInstancesProhibited must be true in $INFO_PLIST"
  exit 1
}

grep -q 'LSMultipleInstancesProhibited: true' "$PROJECT_YML" || {
  echo "ERROR: LSMultipleInstancesProhibited: true missing in $PROJECT_YML"
  exit 1
}

grep -q 'applicationWillFinishLaunching' "$APP_SWIFT" || {
  echo "ERROR: applicationWillFinishLaunching missing in $APP_SWIFT"
  exit 1
}
grep -q 'SingleInstanceLaunchGuard' "$APP_SWIFT" || {
  echo "ERROR: SingleInstanceLaunchGuard not used in $APP_SWIFT"
  exit 1
}
grep -q 'Window("CozyBrew", id: "main-window")' "$APP_SWIFT" || {
  echo "ERROR: main Window scene missing in $APP_SWIFT"
  exit 1
}
grep -q 'CommandGroup(replacing: .newItem)' "$APP_SWIFT" || {
  echo "ERROR: new window menu disabled in $APP_SWIFT"
  exit 1
}

echo "OK: single-instance policy sources (CozyBrewApp)"