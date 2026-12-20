#!/usr/bin/env bash
# Periphery 用 Index Store を xcodebuild で生成 (.periphery.yml の project / 先頭 scheme)。
# S2J 共通 (正本: s2j-cozy-brew)。各リポの scripts/ で同一内容を維持する。
#
# 環境変数:
#   PERIPHERY_INDEX_DESTINATION — 既定 platform=macOS (iOS アプリは generic/platform=iOS Simulator 等)
#   CODE_SIGNING_ALLOWED         — 未設定時は NO (CI / lint 向け)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

PERIPHERY_YML="$ROOT/.periphery.yml"
if [[ ! -f "$PERIPHERY_YML" ]]; then
  echo "error: .periphery.yml がありません: $PERIPHERY_YML" >&2
  exit 1
fi

project="$(sed -n 's/^project:[[:space:]]*//p' "$PERIPHERY_YML" | head -1 | tr -d '\r')"
scheme="$(awk '/^schemes:/{getline; gsub(/^  - /,""); print; exit}' "$PERIPHERY_YML" | tr -d '\r')"
if [[ -z "$project" || -z "$scheme" ]]; then
  echo "error: .periphery.yml から project / schemes を読めません" >&2
  exit 1
fi

destination="${PERIPHERY_INDEX_DESTINATION:-platform=macOS}"
sign="${CODE_SIGNING_ALLOWED:-NO}"

echo "== Index Store build for Periphery: ${project} / ${scheme} (${destination}) =="
xcodebuild build \
  -project "$project" \
  -scheme "$scheme" \
  -destination "$destination" \
  CODE_SIGNING_ALLOWED="$sign" \
  COMPILER_INDEX_STORE_ENABLE=YES