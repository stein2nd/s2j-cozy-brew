#!/usr/bin/env bash
# Maintenance Store 用 App Group の entitlements とコンテナパスを確認する。
# --sources-only: リポジトリ内の entitlements / project.yml のみ (CI・lint:swift 向け)
set -euo pipefail

APP_GROUP="group.com.s2j.maintenance"
ENTITLEMENTS_PATH="CozyBrewApp/CozyBrewApp.entitlements"
PROJECT_YML_PATH="project.yml"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

verify_sources_only() {
  cd "$REPO_ROOT"
  if [[ ! -f "$ENTITLEMENTS_PATH" ]]; then
    echo "ERROR: missing $ENTITLEMENTS_PATH"
    return 1
  fi
  if ! grep -q "$APP_GROUP" "$ENTITLEMENTS_PATH"; then
    echo "ERROR: $APP_GROUP not found in $ENTITLEMENTS_PATH"
    return 1
  fi
  if [[ ! -f "$PROJECT_YML_PATH" ]]; then
    echo "ERROR: missing $PROJECT_YML_PATH"
    return 1
  fi
  if ! grep -q "$APP_GROUP" "$PROJECT_YML_PATH"; then
    echo "ERROR: $APP_GROUP not found in $PROJECT_YML_PATH (xcodegen 正本)"
    return 1
  fi
  if ! grep -q 'REGISTER_APP_GROUPS: YES' "$PROJECT_YML_PATH"; then
    echo "ERROR: REGISTER_APP_GROUPS: YES not found in $PROJECT_YML_PATH (xcodegen 後に Issues ダイアログが出る)"
    return 1
  fi
  PBXPROJ="s2j-cozy-brew.xcodeproj/project.pbxproj"
  if [[ -f "$PBXPROJ" ]] && ! grep -q 'REGISTER_APP_GROUPS = YES' "$PBXPROJ"; then
    echo "ERROR: REGISTER_APP_GROUPS missing in $PBXPROJ — run: npm run xcode:generate"
    return 1
  fi
  echo "OK: $APP_GROUP in $ENTITLEMENTS_PATH and $PROJECT_YML_PATH (REGISTER_APP_GROUPS)"
}

if [[ "${1:-}" == "--sources-only" ]]; then
  verify_sources_only
  exit $?
fi

cd "$REPO_ROOT"
CONTAINER="${HOME}/Library/Group Containers/${APP_GROUP}/S2JMaintenance"
FALLBACK="${HOME}/Library/Application Support/com.s2j.CozyBrew/S2JMaintenance"

check_app() {
  local app_path="$1"
  if [[ ! -d "$app_path" ]]; then
    echo "SKIP (not found): $app_path"
    return 0
  fi
  echo "=== $app_path ==="
  if codesign -d --entitlements - "$app_path" 2>/dev/null | grep -q "$APP_GROUP"; then
    echo "OK: application-groups contains $APP_GROUP"
  else
  echo "WARN: $APP_GROUP not found in signed entitlements (Developer 登録または再署名が必要な可能性)"
  codesign -d --entitlements - "$app_path" 2>/dev/null | head -20 || true
  fi
}

echo "App Group container: $CONTAINER"
if [[ -d "$CONTAINER" ]]; then
  ls -la "$CONTAINER" || true
else
  echo "(container directory not created yet — App Group 有効な署名で起動後に作成されます)"
fi

echo ""
echo "Fallback store: $FALLBACK"
if [[ -d "$FALLBACK" ]]; then
  ls -la "$FALLBACK" || true
fi

echo ""
for candidate in \
  "${HOME}/Library/Developer/Xcode/DerivedData"/*/Build/Products/Debug/CozyBrewApp.app \
  "${HOME}/Library/Developer/Xcode/DerivedData"/*/Build/Products/Debug/CLIManagerApp.app \
  "/Applications/S2J Cozy Brew.app" \
  "/Applications/S2J CLI Manager.app"
do
  for app in $candidate; do
    [[ -d "$app" ]] || continue
    check_app "$app"
  done
done