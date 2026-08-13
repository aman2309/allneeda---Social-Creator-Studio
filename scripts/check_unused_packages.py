#!/usr/bin/env python3
"""Fail if pubspec.yaml declares packages that are not referenced in Dart code."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PUBSPEC = ROOT / "pubspec.yaml"

# Packages that are valid without a Dart import.
KEEP = {
    "flutter",
    "flutter_localizations",
    "flutter_test",
    "cupertino_icons",
    "flutter_lints",
    "flutter_launcher_icons",
    "mockito",
    "build_runner",
}

SKIP_KEYS = {"sdk", "flutter"}


def parse_section(text: str, heading: str) -> list[str]:
    names: list[str] = []
    in_section = False
    for line in text.splitlines():
        if re.match(rf"^{heading}:\s*$", line):
            in_section = True
            continue
        if in_section:
            if (
                line
                and not line.startswith(" ")
                and not line.startswith("\t")
                and not line.startswith("#")
            ):
                break
            stripped = line.strip()
            if not stripped or stripped.startswith("#"):
                continue
            match = re.match(r"^([a-zA-Z0-9_]+)\s*:", stripped)
            if match:
                name = match.group(1)
                if name not in SKIP_KEYS:
                    names.append(name)
    return names


def dart_sources() -> str:
    files = list(ROOT.glob("lib/**/*.dart"))
    files += list(ROOT.glob("test/**/*.dart"))
    files += list(ROOT.glob("*.dart"))
    chunks: list[str] = []
    for path in files:
        try:
            chunks.append(path.read_text(encoding="utf-8", errors="ignore"))
        except OSError:
            continue
    return "\n".join(chunks)


def is_used(name: str, dart_blob: str, extras: str) -> bool:
    if name in KEEP:
        return True
    pattern = rf"package:{re.escape(name)}(/|['\"])"
    if re.search(pattern, dart_blob):
        return True
    return bool(re.search(pattern, extras))


def main() -> int:
    pubspec = PUBSPEC.read_text(encoding="utf-8")
    analysis = (ROOT / "analysis_options.yaml").read_text(encoding="utf-8")
    dart_blob = dart_sources()
    extras = analysis

    unused: list[str] = []
    for name in parse_section(pubspec, "dependencies") + parse_section(
        pubspec, "dev_dependencies"
    ):
        if not is_used(name, dart_blob, extras):
            unused.append(name)

    if unused:
        print("Unused packages in pubspec.yaml:")
        for name in unused:
            print(f"  - {name}")
        print("\nRemove them from pubspec.yaml or import them in Dart code.")
        return 1

    print("No unused packages found in pubspec.yaml.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
