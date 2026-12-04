#!/usr/bin/env python3
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
REPLACEMENTS = [
    ('Zangetsu account', 'AniAura account'),
    ('browsing Zangetsu', 'browsing AniAura'),
    ('Update Zangetsu on this phone', 'Update AniAura on this phone'),
    ("TV’s Zangetsu remote", "TV’s AniAura remote"),
    ('Browsing Zangetsu', 'Browsing AniAura'),
]
for path in ROOT.rglob('*'):
    if path.suffix not in {'.dart', '.arb', '.md', '.xml', '.kt', '.swift'}:
        continue
    if 'logo_chunks' in str(path):
        continue
    try:
        t = path.read_text(encoding='utf-8')
    except Exception:
        continue
    orig = t
    for a, b in REPLACEMENTS:
        t = t.replace(a, b)
    if t != orig:
        path.write_text(t, encoding='utf-8')
        print('updated', path.relative_to(ROOT))
