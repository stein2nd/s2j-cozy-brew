#!/usr/bin/env python3
"""en.lproj/Localizable.strings を正本に、ja のキー集合・並びを追随させる。

使い方:
  python3 scripts/sync-localizable-strings.py --check   # 不足キーがあれば exit 1
  python3 scripts/sync-localizable-strings.py --write  # ja を en の構造に合わせて更新
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
EN_PATH = REPO / "Sources/CozyBrewUIComponents/Resources/en.lproj/Localizable.strings"
JA_PATH = REPO / "Sources/CozyBrewUIComponents/Resources/ja.lproj/Localizable.strings"

KEY_RE = re.compile(r'^\s*"(?P<key>[^"]+)"\s*=\s*"(?P<value>(?:\\.|[^"\\])*)"\s*;\s*$')


def parse_values(path: Path) -> dict[str, str]:
    values: dict[str, str] = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        match = KEY_RE.match(line)
        if match:
            values[match.group("key")] = match.group("value")
    return values


def en_template_lines() -> list[str]:
    return EN_PATH.read_text(encoding="utf-8").splitlines()


def build_ja_lines(existing_ja: dict[str, str]) -> tuple[list[str], list[str]]:
    """Returns (output lines, list of keys that fell back to English)."""
    missing_translations: list[str] = []
    out: list[str] = []
    en_values = parse_values(EN_PATH)

    for line in en_template_lines():
        match = KEY_RE.match(line)
        if not match:
            out.append(line)
            continue

        key = match.group("key")
        en_value = match.group("value")
        if key in existing_ja:
            ja_value = existing_ja[key]
        else:
            ja_value = en_value
            missing_translations.append(key)

        # Keep same escaping as source (values are already escaped in files).
        out.append(f'"{key}" = "{ja_value}";')

    return out, missing_translations


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--check", action="store_true", help="Report ja keys missing vs en")
    group.add_argument("--write", action="store_true", help="Rewrite ja following en structure")
    args = parser.parse_args()

    if not EN_PATH.is_file():
        print(f"ERROR: missing {EN_PATH}", file=sys.stderr)
        return 1

    en_keys = set(parse_values(EN_PATH))
    ja_keys = set(parse_values(JA_PATH)) if JA_PATH.is_file() else set()
    only_en = sorted(en_keys - ja_keys)
    only_ja = sorted(ja_keys - en_keys)

    if only_ja:
        print("WARN: keys only in ja (will be dropped on --write):", ", ".join(only_ja))

    if args.check:
        if only_en:
            print("Missing keys in ja.lproj:", ", ".join(only_en))
            return 1
        print(f"OK: ja follows en ({len(en_keys)} keys)")
        return 0

    existing_ja = parse_values(JA_PATH) if JA_PATH.is_file() else {}
    lines, added = build_ja_lines(existing_ja)
    JA_PATH.parent.mkdir(parents=True, exist_ok=True)
    JA_PATH.write_text("\n".join(lines) + "\n", encoding="utf-8")

    if added:
        print("Added keys (English fallback — translate in ja.lproj):")
        for key in added:
            print(f"  {key}")
    else:
        print(f"Wrote {JA_PATH} ({len(en_keys)} keys, structure matches en)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())