#!/usr/bin/env python3
"""Restore working AniAura sources phone UI from upstream Zangetsu."""
from pathlib import Path
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
PHONE = ROOT / "lib/features/sources/AniAura_sources_screen_phone.dart"
URL = (
    "https://raw.githubusercontent.com/Spyou/Zangetsu/main/"
    "lib/features/sources/zangetsu_sources_screen_phone.dart"
)

def main() -> None:
    data = urllib.request.urlopen(URL, timeout=60).read().decode("utf-8")
    data = data.replace(
        "part of 'zangetsu_sources_screen.dart';",
        "part of 'AniAura_sources_screen.dart';",
    )
    data = data.replace("ZangetsuSourcesScreen", "AniAuraSourcesScreen")
    data = data.replace("zangetsuProviders", "aniAuraProviders")
    data = data.replace("Zangetsu", "AniAura")
    data = data.replace("zangetsu", "AniAura")
    PHONE.write_text(data)
    if "_showAddRepoDialog" not in data:
        raise SystemExit("restore failed: missing add-repo dialog")
    if "onPressed: () {}" in data:
        raise SystemExit("restore failed: empty FAB still present")
    print(f"restored sources phone UI ({len(data)} bytes)")


if __name__ == "__main__":
    main()
