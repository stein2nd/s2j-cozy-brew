#!/usr/bin/env bash
# リリース commit / push に含めるべきパスの差分を検出する。
#
#   --suggest   ビルド後: 未コミットの追跡パスを表示（exit 0）
#   --require-clean  タグ前: 追跡パスに差分があれば失敗（exit 1）
#
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=release-commit-lib.sh
source "$ROOT/scripts/release-commit-lib.sh"

RELEASE_COMMIT_PATHS=()

usage() {
  sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'
  echo ""
  echo "  --suggest         差分があるパスを表示（リリース作業の git add 候補）"
  echo "  --require-clean   差分があれば exit 1（tag push / GitHub Release 前）"
}

collect_dirty_paths() {
  local out=() p
  for p in "${RELEASE_COMMIT_PATHS[@]}"; do
    if [[ ! -e "$p" && ! -L "$p" ]]; then
      if git ls-files --error-unmatch "$p" &>/dev/null; then
        out+=("$p")
      fi
      continue
    fi
    if ! git ls-files --error-unmatch "$p" &>/dev/null; then
      out+=("$p")
      continue
    fi
    if ! git diff --quiet -- "$p" 2>/dev/null; then
      out+=("$p")
      continue
    fi
    if ! git diff --cached --quiet -- "$p" 2>/dev/null; then
      out+=("$p")
      continue
    fi
  done
  if ((${#out[@]} > 0)); then
    printf '%s\n' "${out[@]}"
  fi
}

MODE=""
case "${1:-}" in
  --suggest) MODE=suggest ;;
  --require-clean) MODE=require_clean ;;
  -h|--help|help)
    usage
    exit 0
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac

RELEASE_COMMIT_PATHS=()
while IFS= read -r _release_path_line; do
  [[ -n "$_release_path_line" ]] && RELEASE_COMMIT_PATHS+=("$_release_path_line")
done < <(build_release_commit_paths)

"$ROOT/scripts/refresh-committed-xcodeproj.sh" >/dev/null

DIRTY_LIST="$(collect_dirty_paths || true)"

if [[ -z "$DIRTY_LIST" ]]; then
  echo "OK: リリース追跡パスに未コミットの差分はありません"
  exit 0
fi

echo "次を GitHub への commit / push に含めてください:"
while IFS= read -r line; do
  [[ -n "$line" ]] && printf '  %s\n' "$line"
done <<<"$DIRTY_LIST"
ADD_ARGS="$(echo "$DIRTY_LIST" | tr '\n' ' ' | sed 's/ $//')"
echo ""
echo "  git add $ADD_ARGS"
echo "  git commit -m \"...\""

if [[ "$MODE" == "require_clean" ]]; then
  echo "" >&2
  echo "error: 上記をコミットしてから tag push / GitHub Release を実行してください" >&2
  exit 1
fi

exit 0