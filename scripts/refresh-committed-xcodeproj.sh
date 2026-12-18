#!/usr/bin/env bash
# xcodebuild が書き換える project.pbxproj / 共有 .xcscheme を、正本 project.yml へ戻す。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=release-commit-lib.sh
source "$ROOT/scripts/release-commit-lib.sh"

refresh_committed_xcodeproj