#!/usr/bin/env python3
"""Restore working AniAura sources phone+TV UI from upstream Zangetsu."""
from pathlib import Path
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
BASE = (
    "https://raw.githubusercontent.com/Spyou/Zangetsu/main/"
    "lib/features/sources/"
)


def _adapt(text: str) -> str:
    text = text.replace(
        "part of 'zangetsu_sources_screen.dart';",
        "part of 'AniAura_sources_screen.dart';",
    )
    text = text.replace("ZangetsuSourcesScreen", "AniAuraSourcesScreen")
    text = text.replace("zangetsuProviders", "aniAuraProviders")
    text = text.replace("Zangetsu", "AniAura")
    text = text.replace("zangetsu", "AniAura")
    return text


def _fetch(name: str) -> str:
    url = BASE + name
    return urllib.request.urlopen(url, timeout=60).read().decode("utf-8")


def main() -> None:
    phone = _adapt(_fetch("zangetsu_sources_screen_phone.dart"))
    tv = _adapt(_fetch("zangetsu_sources_screen_tv.dart"))

    # Shared library scope: only one definition of helpers allowed.
    # Keep helpers on phone; strip duplicate class decls from TV if present.
    for cls in ("_ZNsfwBadge",):
        marker = f"class {cls} "
        if marker in phone and marker in tv:
            # Drop the TV copy (from class line through next top-level class or EOF-ish)
            lines = tv.splitlines(keepends=True)
            out = []
            i = 0
            while i < len(lines):
                if lines[i].startswith(marker):
                    i += 1
                    while i < len(lines):
                        if lines[i].startswith("class ") or lines[i].startswith(
                            "/// "
                        ) and i + 1 < len(lines) and lines[i + 1].startswith("class "):
                            break
                        # stop at next top-level class
                        if lines[i].startswith("class "):
                            break
                        i += 1
                    continue
                out.append(lines[i])
                i += 1
            tv = "".join(out)
            print(f"stripped duplicate {cls} from TV part")

    phone_path = ROOT / "lib/features/sources/AniAura_sources_screen_phone.dart"
    tv_path = ROOT / "lib/features/sources/AniAura_sources_screen_tv.dart"
    phone_path.write_text(phone)
    tv_path.write_text(tv)

    if "_showAddRepoDialog" not in phone:
        raise SystemExit("restore failed: missing add-repo dialog on phone")
    if "onPressed: () {}" in phone:
        raise SystemExit("restore failed: empty FAB still present")
    print(f"restored phone ({len(phone)} bytes), tv ({len(tv)} bytes)")


if __name__ == "__main__":
    main()
