#!/usr/bin/env python3
"""Restore working AniAura sources phone UI; dedupe shared classes vs TV."""
from pathlib import Path
import re
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
URL = (
    "https://raw.githubusercontent.com/Spyou/Zangetsu/main/"
    "lib/features/sources/zangetsu_sources_screen_phone.dart"
)
PHONE = ROOT / "lib/features/sources/AniAura_sources_screen_phone.dart"
TV = ROOT / "lib/features/sources/AniAura_sources_screen_tv.dart"


def main() -> None:
    text = urllib.request.urlopen(URL, timeout=60).read().decode("utf-8")
    text = text.replace(
        "part of 'zangetsu_sources_screen.dart';",
        "part of 'AniAura_sources_screen.dart';",
    )
    text = text.replace("ZangetsuSourcesScreen", "AniAuraSourcesScreen")
    text = text.replace("zangetsuProviders", "aniAuraProviders")
    text = text.replace("Zangetsu", "AniAura")
    text = text.replace("zangetsu", "AniAura")
    PHONE.write_text(text)

    if "_showAddRepoDialog" not in text:
        raise SystemExit("missing add-repo dialog")
    if "onPressed: () {}" in text:
        raise SystemExit("empty FAB still present")

    # Phone + TV are `part of` the same library. Duplicate private classes fail.
    if TV.exists():
        tv = TV.read_text()
        # Remove full class _ZNsfwBadge from TV if phone defines it.
        if "class _ZNsfwBadge" in text and "class _ZNsfwBadge" in tv:
            tv2, n = re.subn(
                r"class _ZNsfwBadge\b.*?(?=\nclass |\Z)",
                "// _ZNsfwBadge lives in phone part\n",
                tv,
                count=1,
                flags=re.S,
            )
            if n:
                TV.write_text(tv2)
                print("removed duplicate _ZNsfwBadge from TV")

    print(f"restored phone UI ({len(text)} bytes)")


if __name__ == "__main__":
    main()
