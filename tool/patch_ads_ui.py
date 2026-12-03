#!/usr/bin/env python3
"""One-shot / idempotent: home banner + minSdk + settings entry."""
from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def patch_home() -> None:
    p = ROOT / "lib/features/home/home_screen.dart"
    t = p.read_text()
    if "BannerAdSlot" in t:
        print("home_screen: banner already present")
        return
    if "import '../../core/ads/banner_ad_slot.dart';" not in t:
        t = t.replace(
            "import '../../core/app_mode.dart';\n",
            "import '../../core/ads/banner_ad_slot.dart';\nimport '../../core/app_mode.dart';\n",
        )
    needle = "              ),\n            ),\n          ],\n        ),\n      ),\n    );\n  }\n}\n\n/// Header download shortcut"
    insert = (
        "              ),\n"
        "            const Positioned(\n"
        "              left: 0,\n"
        "              right: 0,\n"
        "              bottom: 0,\n"
        "              child: BannerAdSlot(placement: 'home'),\n"
        "            ),\n"
        "            ),\n"
        "          ],\n"
        "        ),\n"
        "      ),\n"
        "    );\n"
        "  }\n"
        "}\n\n"
        "/// Header download shortcut"
    )
    if needle not in t:
        raise SystemExit("home_screen: scaffold close marker not found")
    t = t.replace(needle, insert, 1)
    p.write_text(t)
    print("home_screen: BannerAdSlot added")


def patch_minsdk() -> None:
    p = ROOT / "android/app/build.gradle.kts"
    t = p.read_text()
    if "minSdk = maxOf" in t or "// AniAura: floor" in t:
        print("minSdk: already patched")
        return
    old = "        minSdk = flutter.minSdkVersion\n"
    new = (
        "        // Floor at 21 (Android 5.0): Flutter + Google Mobile Ads + modern\n"
        "        // media stack. Older OS versions are not practical in 2026.\n"
        "        minSdk = maxOf(flutter.minSdkVersion, 21)\n"
    )
    if old not in t:
        raise SystemExit("minSdk line not found")
    p.write_text(t.replace(old, new, 1))
    print("minSdk: floored at 21")


def patch_settings_hub() -> None:
    """Link AniAura+ from the first settings list we can find."""
    candidates = [
        ROOT / "lib/features/settings/settings_screen.dart",
        ROOT / "lib/features/settings/settings_hub_screen.dart",
        ROOT / "lib/features/settings/main_settings_screen.dart",
    ]
    for p in candidates:
        if not p.exists():
            continue
        t = p.read_text()
        if "AniAuraPlusScreen" in t:
            print(f"{p.name}: plus entry exists")
            return
        if "aniaura_plus_screen.dart" not in t:
            # add import after first relative import block loosely
            t = t.replace(
                "import '../../core/theme/app_colors.dart';\n",
                "import '../../core/theme/app_colors.dart';\n"
                "import 'aniaura_plus_screen.dart';\n",
                1,
            )
        # try insert a tile near Donate / support if present
        marker = None
        for m in ("Donate", "donate", "Support", "About"):
            if m in t:
                marker = m
                break
        print(f"{p.name}: present (manual tile may still be needed) marker={marker}")
        p.write_text(t)
        return
    print("settings hub: no known settings screen file")


def main() -> None:
    patch_home()
    patch_minsdk()
    patch_settings_hub()


if __name__ == "__main__":
    main()
