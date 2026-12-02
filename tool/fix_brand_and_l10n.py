#!/usr/bin/env python3
"""Repository migration for AniAura renames + leftover merge conflict cleanup.

This script is intentionally idempotent. It is run before dependency resolution
and generation in CI so stale Zangetsu/AniAura merge artifacts cannot break a
build, even when the checkout contains generated localization files or
unresolved conflict markers.
"""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]

# Ordered replacements: more specific first
REPLACEMENTS = [
    ("package:AniAura_source_bridge/", "package:zangetsu_source_bridge/"),
    ("AniAura_source_bridge.dart", "zangetsu_source_bridge.dart"),
    ('"AniAuraProviders"', '"aniAuraProviders"'),
    ("AniAuraProviders", "aniAuraProviders"),
    # Invalid ARB key that starts with uppercase
    ('"AniAura":', '"aniAura":'),
    # Dart code that still calls the old generated getter
    ("context.l10n.AniAura", "context.l10n.aniAura"),
    ("l10n.AniAura", "l10n.aniAura"),
]

# Conflict marker pattern: keep the HEAD (AniAura) side
CONFLICT_RE = re.compile(
    r"<<<<<<<[^\n]*\n(.*?)=======\n.*?>>>>>>>[^\n]*\n",
    re.DOTALL,
)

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
    # Strip conflict markers first (prefer HEAD / AniAura side)
    updated, n_conflicts = CONFLICT_RE.subn(r"\1", updated)
    for old, new in REPLACEMENTS:
        updated = updated.replace(old, new)
    if updated != text:
        path.write_text(updated, encoding="utf-8")
        changed.append(f"{path.relative_to(ROOT)}" + (f" (resolved {n_conflicts} conflicts)" if n_conflicts else ""))

print("Migrated stale package/localization names / conflict markers in:")
for item in changed:
    print("- " + item)
if not changed:
    print("(nothing to change)")
