#!/usr/bin/env bash
# Release ビルド済み CozyBrewApp.app を配布名「S2J Cozy Brew.app」の zip にまとめる。
# 既定入力: build/DerivedData/Build/Products/Release/CozyBrewApp.app (npm run build:release)
#
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

DERIVED_DATA="${DERIVED_DATA:-$ROOT/build/DerivedData}"
CONFIGURATION="Release"
PRODUCT_NAME="CozyBrewApp.app"
DISPLAY_APP="S2J Cozy Brew.app"
SRC="${RELEASE_APP_SRC:-$DERIVED_DATA/Build/Products/$CONFIGURATION/$PRODUCT_NAME}"
STAGING="$ROOT/build/release-asset"
VERSION="$(node -p "require('./package.json').version")"
ZIP="$ROOT/build/S2J-Cozy-Brew-${VERSION}-macOS.zip"

if [[ ! -d "$SRC" ]]; then
  cat >&2 <<EOF
error: Release .app が見つかりません:
  $SRC

先に npm run build:release を実行してください。
EOF
  exit 1
fi

rm -rf "$STAGING"
mkdir -p "$STAGING"
ditto "$SRC" "$STAGING/$DISPLAY_APP"
rm -f "$ZIP"
ditto -c -k --sequesterRsrc --keepParent "$STAGING/$DISPLAY_APP" "$ZIP"
ls -lh "$ZIP"
echo "OK: $ZIP"