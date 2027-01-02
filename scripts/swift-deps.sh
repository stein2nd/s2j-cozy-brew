#!/usr/bin/env bash
# SPM 依存の確認・要件更新・入れ直し (npm: ncu / ncu -u / npm install に相当)
#
# 使用方法:
#   ./scripts/swift-deps.sh check    # 更新があるか確認 (ncu)
#   ./scripts/swift-deps.sh update   # Package.swift の from: を最新 tag に上げてから入れ直し (ncu -u + install)
#   ./scripts/swift-deps.sh install  # クリーンに解決・取得 (npm install)
#
# npm スクリプト:
#   npm run swift:ncu
#   npm run swift:ncu:update
#   npm run swift:install
#
# 環境変数:
#   SWIFT_DEPS_SKIP_RESET=1  — install/update 時の swift package reset をスキップ
#   SWIFT_DEPS_VERBOSE=1     — reset 失敗時に swift 自体の stderr も表示

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

# swift.org 単体 toolchain (TOOLCHAINS) と Xcode SDK の組み合わせでは SPM の manifest コンパイルが失敗することがあるため、
# 利用可能なら Xcode 同梱の Swift を使う (CI / xcode-select 正本と一致)。
swift_pkg() {
  if xcode-select -p &>/dev/null; then
    env -u TOOLCHAINS xcrun swift "$@"
  else
    swift "$@"
  fi
}

PACKAGE_SWIFT="$ROOT/Package.swift"
PACKAGE_RESOLVED="$ROOT/Package.resolved"

xcode_package_resolved() {
  if [[ -f "$ROOT/project.yml" ]]; then
    local proj_name
    proj_name="$(sed -n 's/^name:[[:space:]]*//p' "$ROOT/project.yml" | head -1)"
    if [[ -n "$proj_name" && -d "$ROOT/${proj_name}.xcodeproj" ]]; then
      echo "$ROOT/${proj_name}.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
      return 0
    fi
  fi
  local proj
  for proj in "$ROOT"/*.xcodeproj; do
    [[ -d "$proj" ]] || continue
    echo "$proj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
    return 0
  done
  return 1
}

package_swift_has_remote_deps() {
  grep -qE '\.package[[:space:]]*\(' "$PACKAGE_SWIFT"
}

sync_xcode_resolved() {
  if [[ ! -f "$PACKAGE_RESOLVED" ]]; then
    return 0
  fi
  local xcode_resolved
  if ! xcode_resolved="$(xcode_package_resolved)"; then
    echo "Xcode プロジェクト未生成のため Package.resolved の Xcode 同期をスキップ (xcodegen generate 後に再実行可)"
    return 0
  fi
  mkdir -p "$(dirname "$xcode_resolved")"
  cp "$PACKAGE_RESOLVED" "$xcode_resolved"
  echo "同期: ${xcode_resolved#"$ROOT/"}"
}

cmd_check() {
  if [[ ! -f "$PACKAGE_RESOLVED" ]]; then
    if ! package_swift_has_remote_deps; then
      echo "Package.swift に .package 依存はありません (Package.resolved は不要)"
      exit 0
    fi
    echo "Package.resolved がありません。npm install 相当: ./scripts/swift-deps.sh install"
    exit 1
  fi

  python3 - "$PACKAGE_SWIFT" "$PACKAGE_RESOLVED" <<'PY'
import json
import re
import subprocess
import sys
from pathlib import Path

def path_package_identities(package_swift_text: str) -> list[tuple[str, str]]:
    out: list[tuple[str, str]] = []
    for rel in re.findall(r"\.package\(path:\s*\"([^\"]+)\"\)", package_swift_text):
        name = Path(rel.rstrip("/")).name or rel
        out.append((name, rel))
    return out

package_swift = Path(sys.argv[1]).read_text()
resolved = json.loads(Path(sys.argv[2]).read_text())
pins = {p["identity"]: p for p in resolved.get("pins", [])}

def remote_main(url: str) -> str:
    out = subprocess.check_output(
        ["git", "ls-remote", url, "refs/heads/main"],
        text=True,
        stderr=subprocess.DEVNULL,
    ).strip()
    return out.split()[0] if out else ""

def latest_tag(url: str) -> str:
    out = subprocess.check_output(
        ["git", "ls-remote", "--tags", url],
        text=True,
        stderr=subprocess.DEVNULL,
    )
    tags = []
    for line in out.splitlines():
        parts = line.split()
        if len(parts) < 2 or parts[1].endswith("^{}"):
            continue
        tag = parts[1].removeprefix("refs/tags/")
        # v2.0.31 / 2.0.31 の両方 (S2J リポは Git tag を v 付きに統一)
        if re.match(r"^v?\d+\.\d+\.\d+", tag):
            tags.append(tag)
    if not tags:
        return ""
    tags.sort(key=lambda t: [int(x) for x in re.findall(r"\d+", t)])
    return tags[-1]

branch_deps = re.findall(
    r'\.package\(url:\s*"([^"]+)",\s*branch:\s*"([^"]+)"\)',
    package_swift,
)
from_deps = re.findall(
    r'\.package\(url:\s*"([^"]+)",\s*from:\s*"([^"]+)"\)',
    package_swift,
)

def _cmp(a: str, b: str) -> int:
    def parts(v: str):
        return [int(x) for x in re.findall(r"\d+", v)]
    pa, pb = parts(a), parts(b)
    return (pa > pb) - (pa < pb)

outdated = False

for url, branch in branch_deps:
    identity = url.rstrip("/").rsplit("/", 1)[-1].removesuffix(".git")
    pin = pins.get(identity, {})
    current = pin.get("state", {}).get("revision", "(未解決)")
    remote = remote_main(url) if branch == "main" else ""
    if not remote:
        print(f"? {identity}: remote {branch} を取得できません ({url})")
        continue
    tag = latest_tag(url)
    if current != remote:
        outdated = True
        print(f"↑ {identity}: {current[:7]} → {remote[:7]} ({branch})")
    else:
        print(f"✓ {identity}: {current[:7]} ({branch} は最新)")
    if tag:
        print(f"  latest tag: {tag}")

for url, req in from_deps:
    identity = url.rstrip("/").rsplit("/", 1)[-1].removesuffix(".git")
    tag = latest_tag(url)
    if not tag:
        print(f"? {identity}: tag を取得できません ({url})")
        continue
    if _cmp(tag, req) > 0:
        outdated = True
        print(f"↑ {identity}: Package.swift from \"{req}\" → 最新 tag \"{tag}\" に更新可能")
    else:
        print(f"✓ {identity}: from \"{req}\" (最新 tag {tag})")

for name, rel in path_package_identities(package_swift):
    print(f"○ {name}: path \"{rel}\" (Package.resolved の pins 対象外 — ビルド時に隣接ディレクトリを参照)")

if not branch_deps and not from_deps and not path_package_identities(package_swift):
    print("Package.swift に .package 依存はありません")

sys.exit(1 if outdated else 0)
PY
}

cmd_bump_package_swift() {
  python3 - "$PACKAGE_SWIFT" <<'PY'
import re
import subprocess
import sys
from pathlib import Path

path = Path(sys.argv[1])
content = path.read_text()

def latest_tag(url: str) -> str:
    out = subprocess.check_output(["git", "ls-remote", "--tags", url], text=True)
    tags = []
    for line in out.splitlines():
        parts = line.split()
        if len(parts) < 2 or parts[1].endswith("^{}"):
            continue
        tag = parts[1].removeprefix("refs/tags/")
        if re.match(r"^v?\d+\.\d+\.\d+", tag):
            tags.append(tag)
    if not tags:
        return ""

    def semver_parts(t: str):
        m = re.match(r"^v?(\d+\.\d+\.\d+)", t)
        return [int(x) for x in m.group(1).split(".")] if m else [0]

    tags.sort(key=semver_parts)
    best = tags[-1]
    # Package.swift の from: は v なし SemVer が慣例
    return re.sub(r"^v", "", best)

def cmp(a: str, b: str) -> int:
    pa = [int(x) for x in re.findall(r"\d+", a)]
    pb = [int(x) for x in re.findall(r"\d+", b)]
    return (pa > pb) - (pa < pb)

pattern = re.compile(
    r'(\.package\(url:\s*")([^"]+)(",\s*from:\s*")([^"]+)("\))'
)

changed = False

def repl(m: re.Match) -> str:
    global changed
    prefix, url, mid, current, suffix = m.group(1), m.group(2), m.group(3), m.group(4), m.group(5)
    tag = latest_tag(url)
    if tag and cmp(tag, current) > 0:
        changed = True
        identity = url.rstrip("/").rsplit("/", 1)[-1].removesuffix(".git")
        print(f"Package.swift: {identity} from \"{current}\" → \"{tag}\"")
        return f"{prefix}{url}{mid}{tag}{suffix}"
    return m.group(0)

content = pattern.sub(repl, content)
if changed:
    path.write_text(content)
else:
    branch_count = len(re.findall(r'branch:\s*"', content))
    from_count = len(re.findall(r'from:\s*"', content))
    if branch_count:
        print("Package.swift: branch 指定の依存は manifest 変更不要 (main 追従)")
    elif not from_count:
        print("Package.swift: 更新対象の .package 依存はありません")
    else:
        print("Package.swift: from: の更新は不要")
PY
}

# ok | skipped_env | skipped_in_use | failed
SWIFT_DEPS_RESET_STATUS="ok"

build_dir_in_use() {
  [[ -d "$ROOT/.build" ]] || return 1
  lsof +D "$ROOT/.build" 2>/dev/null | head -1 | grep -q .
}

run_package_reset() {
  SWIFT_DEPS_RESET_STATUS="ok"
  if [[ "${SWIFT_DEPS_SKIP_RESET:-}" == "1" ]]; then
    echo "SWIFT_DEPS_SKIP_RESET=1 — swift package reset をスキップ"
    SWIFT_DEPS_RESET_STATUS="skipped_env"
    return 0
  fi
  if build_dir_in_use; then
    echo "注意: .build が他プロセス使用中のため swift package reset をスキップします (SourceKit / swift-frontend 等)。"
    echo "  続行: Package.resolved を削除して swift package update を実行します。"
    SWIFT_DEPS_RESET_STATUS="skipped_in_use"
    return 0
  fi
  echo "swift package reset"
  local err_file
  err_file="$(mktemp)"
  if swift_pkg package reset 2>"$err_file"; then
    rm -f "$err_file"
    return 0
  fi
  if [[ "${SWIFT_DEPS_VERBOSE:-}" == "1" ]] && [[ -s "$err_file" ]]; then
    cat "$err_file" >&2
  fi
  rm -f "$err_file"
  echo ""
  echo "警告: swift package reset に失敗しました (.build 削除不可)。" >&2
  echo "  他の swift / SourceKit / xcodebuild を終了するか、IDE の Swift インデックス待ちのあと再実行してください。" >&2
  echo "  続行: Package.resolved を削除して swift package update のみ実行します (完全クリーンではありません)。" >&2
  SWIFT_DEPS_RESET_STATUS="failed"
  return 0
}

cmd_install() {
  run_package_reset
  rm -f "$PACKAGE_RESOLVED"
  echo "swift package update"
  swift_pkg package update
  sync_xcode_resolved
  python3 - "$PACKAGE_SWIFT" <<'PY'
import re
import sys
from pathlib import Path

text = Path(sys.argv[1]).read_text()
for rel in re.findall(r'\.package\(path:\s*"([^"]+)"\)', text):
    name = Path(rel.rstrip("/")).name or rel
    print(f"参照: {name} ← path \"{rel}\" (pins には載りません)")
PY
  if [[ -f "$PACKAGE_RESOLVED" ]]; then
    echo "完了: Package.resolved を更新しました"
  elif ! package_swift_has_remote_deps; then
    echo "完了: 外部 .package 依存なし (Package.resolved は生成されません)"
  else
    echo "警告: swift package update 後も Package.resolved がありません" >&2
    exit 1
  fi
  if [[ "$SWIFT_DEPS_RESET_STATUS" != "ok" ]]; then
    echo "※ resolve は更新済みです。完全クリーンが必要なら .build を手動削除後に npm run swift:install を再実行してください。"
  fi
}

cmd_update() {
  cmd_bump_package_swift
  cmd_install
}

usage() {
  sed -n '2,12p' "$0"
}

case "${1:-}" in
  check)
    cmd_check
    ;;
  update)
    cmd_update
    ;;
  install)
    cmd_install
    ;;
  -h|--help|help|"")
    usage
    exit 0
    ;;
  *)
    echo "不明なコマンド: $1" >&2
    usage
    exit 1
    ;;
esac