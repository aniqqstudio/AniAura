#!/usr/bin/env python3
import base64
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
chunks = sorted((ROOT / 'tool' / 'logo_chunks').glob('chunk*.txt'))
if not chunks:
    raise SystemExit('no chunks')
b64 = ''.join(p.read_text().strip() for p in chunks)
raw = base64.b64decode(b64)
for name in ('app_icon.png', 'logo_mark.png', 'wordmark.png', 'preview_default.png', 'preview_classic.png', 'preview_crescent.png'):
    p = ROOT / 'assets' / 'icon' / name
    p.write_bytes(raw)
    print('wrote', name, len(raw))
