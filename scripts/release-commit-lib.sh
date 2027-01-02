# release-commit-lib.sh — S2J 共通 (source 専用)
# refresh-committed-xcodeproj.sh / check-release-working-tree.sh から source する。
# project.yml の name: から XcodeGen プロジェクト名を読む。
# 各リポの scripts/ では本ファイルと上記 2 スクリプトを同一内容で維持する (正本: s2j-cozy-brew)。

: "${ROOT:?ROOT must be set before sourcing}"

read_xcodegen_project_name() {
  if [[ ! -f "$ROOT/project.yml" ]]; then
    echo "error: project.yml がありません: $ROOT/project.yml" >&2
    return 1
  fi
  local name
  name="$(sed -n 's/^name:[[:space:]]*//p' "$ROOT/project.yml" | head -1 | tr -d '"')"
  name="${name//$'\r'/}"
  if [[ -z "$name" ]]; then
    echo "error: project.yml に name: がありません" >&2
    return 1
  fi
  printf '%s' "$name"
}

refresh_committed_xcodeproj() {
  local proj_name
  proj_name="$(read_xcodegen_project_name)"
  npm run --silent xcode:generate
  echo "info: XcodeGen で ${proj_name}.xcodeproj（共有スキーム含む）を project.yml から再生成しました"
}

git_tracks() {
  local p="$1"
  git -C "$ROOT" ls-files --error-unmatch "$p" &>/dev/null
}

read_ack_output_path() {
  if [[ ! -f "$ROOT/ack.config.json" ]]; then
    return 0
  fi
  node -e "const j=JSON.parse(require('fs').readFileSync(process.argv[1],'utf8')); process.stdout.write(j.output||'')" \
    "$ROOT/ack.config.json" 2>/dev/null || true
}

build_release_commit_paths() {
  local proj_name ack_out
  proj_name="$(read_xcodegen_project_name)"

  if git_tracks "${proj_name}.xcodeproj/project.pbxproj"; then
    printf '%s\n' \
      "${proj_name}.xcodeproj/project.pbxproj" \
      "${proj_name}.xcodeproj/project.xcworkspace" \
      "${proj_name}.xcodeproj/xcshareddata"
  fi

  if git -C "$ROOT" ls-files .swiftfpm 2>/dev/null | grep -q .; then
    printf '%s\n' ".swiftfpm"
  fi

  printf '%s\n' "project.yml" "package.json"

  if [[ -f "$ROOT/CHANGELOG.md" ]]; then
    printf '%s\n' "CHANGELOG.md"
  fi

  if git_tracks "Package.resolved"; then
    printf '%s\n' "Package.resolved"
  fi

  ack_out="$(read_ack_output_path)"
  if [[ -n "$ack_out" ]]; then
    printf '%s\n' "$ack_out"
    if [[ "$ack_out" == *.md ]]; then
      printf '%s\n' "${ack_out%.md}.notice.json"
    fi
  fi
}