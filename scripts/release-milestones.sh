#!/usr/bin/env bash
# リリース／配布のマイルストーンごとに実行する npm スクリプトの実体。
#
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

usage() {
  cat <<'EOF'
Usage: ./scripts/release-milestones.sh <milestone>

  after-spm-update     SPM 更新後: swift:ncu → xcode:generate → lint:build → xcodeproj 正規化
  before-release-build 配布用 Release の前: version:check (あれば) → swift:ncu
  after-release-build  Release ビルド後: ack (ack.config あり) → commit 候補表示
  before-tag-push      タグ push 前: version:check → swift:ncu → lint:docs → 追跡パスがクリーン
  build-distribution   build:release → ack (あれば) → commit 候補表示
  upload-github-release  package-release-zip → gh release upload (macOS .app 配布リポのみ)
EOF
}

run_npm() {
  npm run --silent "$@" 2>&1
}

has_ack_config() {
  [[ -f "$ROOT/ack.config.json" ]]
}

has_version_sync() {
  [[ -f "$ROOT/scripts/sync-app-version.mjs" ]] || [[ -f "$ROOT/scripts/sync-package-version.mjs" ]]
}

run_version_check() {
  if has_version_sync; then
    run_npm version:check
  fi
}

run_ack_pipeline() {
  if ! has_ack_config; then
    echo "info: ack.config.json が無いため Ack ステップをスキップします (SPM ライブラリ向け)"
    return 0
  fi
  run_npm ack:doctor
  run_npm ack:generate
}

milestone="${1:-}"
case "$milestone" in
  after-spm-update)
    echo "== after-spm-update: SPM pin が最新であること → プロジェクト再生成 → ビルド確認 =="
    run_npm swift:ncu
    run_npm xcode:generate
    run_npm lint:build
    "$ROOT/scripts/refresh-committed-xcodeproj.sh"
    echo "OK: SPM 更新後のゲートを通過しました。続けて Xcode でスモーク (Package / Signing / Run) を推奨します。"
    ;;
  before-release-build)
    echo "== before-release-build: 配布用 Release の前 =="
    if has_version_sync; then
      echo "ヒント: package.json の version を更新したら npm run version:sync を実行してください。"
      if grep -q '"buildNumber"' "$ROOT/package.json" 2>/dev/null; then
        echo "       同じ version で再配布だけなら buildNumber を +1 (npm run version:bump-build) できます。"
      fi
    fi
    run_version_check
    run_npm swift:ncu
    echo "OK: Xcode / build:release で Release Build を実行できます。"
    ;;
  after-release-build)
    echo "== after-release-build: Release ビルド直後 =="
    run_ack_pipeline
    "$ROOT/scripts/check-release-working-tree.sh" --suggest
    if has_ack_config; then
      echo "OK: ACKNOWLEDGEMENTS を更新しました。Run でスモークし、上記パスをコミットしてください。"
    else
      echo "OK: 上記パスをコミットしてから tag を打ってください。"
    fi
    ;;
  before-tag-push)
    echo "== before-tag-push: git tag / GitHub Release の前 =="
    run_version_check
    run_npm swift:ncu
    run_npm lint:docs
    "$ROOT/scripts/check-release-working-tree.sh" --require-clean
    echo "OK: CHANGELOG.md 追記・コミット・tag v\$(node -p \"require('./package.json').version\") を忘れずに。"
    if has_ack_config && [[ -f "$ROOT/scripts/package-release-zip.sh" ]]; then
      echo "    gh release create のあと npm run release:upload-github-asset で .app zip を添付します。"
    fi
    ;;
  build-distribution)
    echo "== build-distribution: 配布用 Release (+ Ack 任意) =="
    run_npm build:release
    run_ack_pipeline
    "$ROOT/scripts/check-release-working-tree.sh" --suggest
    if has_ack_config; then
      echo "OK: build/DerivedData に Release .app。上記パスをコミットしてから tag を打ってください。"
    else
      echo "OK: build/DerivedData に Release Framework。上記パスをコミットしてから tag を打ってください。"
    fi
    ;;
  upload-github-release)
    if ! has_ack_config || [[ ! -f "$ROOT/scripts/package-release-zip.sh" ]]; then
      echo "error: upload-github-release は macOS アプリ配布リポ (ack.config + package-release-zip) 専用です" >&2
      exit 2
    fi
    echo "== upload-github-release: GitHub Release へ配布 zip を添付 =="
    ./scripts/package-release-zip.sh
    ./scripts/upload-github-release-asset.sh
    echo "OK: 配布 zip を Release にアップロードしました。"
    ;;
  ""|-h|--help|help)
    usage
    exit 0
    ;;
  *)
    echo "不明なマイルストーン: $milestone" >&2
    usage >&2
    exit 2
    ;;
esac