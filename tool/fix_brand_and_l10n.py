#!/usr/bin/env python3
"""Repository migration for AniAura renames.

This script is intentionally idempotent. It is run before dependency resolution
and generation in CI so stale Zangetsu/AniAura merge artifacts cannot break a
build, even when the checkout contains generated localization files.
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# Ordered replacements: more specific first
REPLACEMENTS = [
    ("package:AniAura_source_bridge/", "package:zangetsu_source_bridge/"),
    ("AniAura_source_bridge.dart", "zangetsu_source_bridge.dart"),
    ('"AniAuraProviders"', '"aniAuraProviders"'),
    ("AniAuraProviders", "aniAuraProviders"),
    # Fix invalid ARB key that starts with uppercase (not valid lowerCamelCase)
    ('"AniAura":', '"aniAura":'),
]

SUFFIXES = {".dart", ".arb", ".json", ".yaml", ".yml", ".kt", ".xml"}

changed = []
for path in ROOT.rglob("*"):
    if not path.is_file() or path.suffix not in SUFFIXES:
        continue
    if any(part in {".git", "build", ".dart_tool", ".pub-cache"} for part in path.parts):
        continue
    try:
        text = path.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        continue
    updated = text
    for old, new in REPLACEMENTS:
        updated = updated.replace(old, new)
    if updated != text:
        path.write_text(updated, encoding="utf-8")
        changed.append(str(path.relative_to(ROOT)))

print("Migrated stale package/localization names in:")
for item in changed:
    print("- " + item)
