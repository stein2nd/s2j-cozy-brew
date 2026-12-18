#!/usr/bin/env bash
# Periphery を Xcode toolchain 上で実行 (CI swift-quality.yml と同型)。
# PATH 上の swiftly shim が .swift-version と衝突しても lint 成否が左右されないようにする。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if ! xcode-select -p &>/dev/null; then
  echo "error: xcode-select が未設定です (Xcode または CLT をインストールしてください)" >&2
  exit 1
fi

XCODE_DEV="$(xcode-select -p)"
XCODE_TOOLCHAIN="$XCODE_DEV/Toolchains/XcodeDefault.xctoolchain"
INDEX_LIB="$XCODE_TOOLCHAIN/usr/lib"
if [[ ! -f "$INDEX_LIB/libIndexStore.dylib" ]]; then
  echo "error: libIndexStore.dylib が見つかりません: $INDEX_LIB" >&2
  exit 1
fi

export DEVELOPER_DIR="$XCODE_DEV"
export PATH="$XCODE_TOOLCHAIN/usr/bin:$PATH"
export DYLD_LIBRARY_PATH="${INDEX_LIB}${DYLD_LIBRARY_PATH:+:$DYLD_LIBRARY_PATH}"

exec env -u TOOLCHAINS periphery scan --strict "$@"