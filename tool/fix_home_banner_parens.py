#!/usr/bin/env python3
from pathlib import Path

p = Path(__file__).resolve().parents[1] / "lib/features/home/home_screen.dart"
t = p.read_text()

bad = """              ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: BannerAdSlot(placement: 'home'),
            ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Header download shortcut"""

good = """              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: BannerAdSlot(placement: 'home'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Header download shortcut"""

if good in t and bad not in t:
    print("already fixed")
elif bad in t:
    p.write_text(t.replace(bad, good, 1))
    print("fixed home banner parens")
else:
    # Try alternate: missing RefreshIndicator close only
    alt_bad = """              ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: BannerAdSlot(placement: 'home'),
            ),
          ],"""
    alt_good = """              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: BannerAdSlot(placement: 'home'),
            ),
          ],"""
    if alt_bad in t:
        p.write_text(t.replace(alt_bad, alt_good, 1))
        print("fixed via alt pattern")
    else:
        raise SystemExit("pattern not found")
