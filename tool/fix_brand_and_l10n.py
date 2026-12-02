#!/usr/bin/env python3
"""Repository migration for AniAura renames + leftover merge conflict cleanup.

Idempotent. Run before dependency resolution and generation in CI.
"""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]

REPLACEMENTS = [
    ("package:AniAura_source_bridge/", "package:zangetsu_source_bridge/"),
    ("AniAura_source_bridge.dart", "zangetsu_source_bridge.dart"),
    ('"AniAuraProviders"', '"aniAuraProviders"'),
    ("AniAuraProviders", "aniAuraProviders"),
    ('"AniAura":', '"aniAura":'),
    ("context.l10n.AniAura", "context.l10n.aniAura"),
    ("l10n.AniAura", "l10n.aniAura"),
    ("'zangetsu/", "'AniAura/"),
    ('"zangetsu/', '"AniAura/'),
]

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

    def conflict_repl(m):
        head, up = m.group(1), m.group(2)
        chosen = head if head.strip() else up
        if path.name == "phone_playback_launch.dart":
            if "closeDockedPlayback" in up and "closeDockedPlayback" not in head:
                chosen = up
            elif "_onMinimizing" in up and "_onMinimizing" not in head:
                chosen = up
        return chosen.replace("zangetsu/", "AniAura/")

    updated, n_conflicts = CONFLICT_RE.subn(conflict_repl, updated)
    for old, new in REPLACEMENTS:
        updated = updated.replace(old, new)

    if path.name == "player_screen.dart" and "_iosPipChannel" in updated:
        if "static const MethodChannel _iosPipChannel" not in updated and "static const _iosPipChannel" not in updated:
            updated = updated.replace(
                "static const MethodChannel _pipChannel = MethodChannel('AniAura/pip');",
                "static const MethodChannel _pipChannel = MethodChannel('AniAura/pip');\n  static const MethodChannel _iosPipChannel = MethodChannel('AniAura/ios_pip');",
            )

    if path.name == "phone_playback_launch.dart" and "closeDockedPlayback" in updated:
        if "static Future<void> closeDockedPlayback" not in updated:
            updated = updated.replace(
                "class PhoneNativePlayer {",
                "class PhoneNativePlayer {\n  static Future<void> closeDockedPlayback() async {\n    try { await _ch.invokeMethod('closeDocked'); } catch (_) {}\n  }\n  static void Function(bool reveal)? _onMinimizing;\n",
            )

    if updated != text:
        path.write_text(updated, encoding="utf-8")
        changed.append(str(path.relative_to(ROOT)) + (f" (resolved {n_conflicts} conflicts)" if n_conflicts else ""))

print("Migrated:")
for item in changed:
    print("- " + item)
if not changed:
    print("(nothing to change)")
