#!/usr/bin/env python3
"""Ensure assets/icon/app_icon.png exists for flutter_launcher_icons.

Upload your official AniAura mark as assets/icon/app_icon.png (1024x1024 PNG/JPG).
This script only verifies the file; CI then runs `dart run flutter_launcher_icons`.
"""
from __future__ import annotations

import sys
from pathlib import Path


def main() -> int:
    root = Path(__file__).resolve().parents[1]
    icon = root / "assets" / "icon" / "app_icon.png"
    if not icon.is_file():
        print(f"ERROR: missing {icon}", file=sys.stderr)
        print("Upload the AniAura logo to assets/icon/app_icon.png then re-run CI.", file=sys.stderr)
        return 1
    print(f"OK brand icon present: {icon} ({icon.stat().st_size} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
