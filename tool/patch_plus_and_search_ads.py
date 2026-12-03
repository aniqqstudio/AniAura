#!/usr/bin/env python3
"""Link AniAura+ in About, Search banner, respect bannersOnly in AdsService."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def patch_about() -> None:
    p = ROOT / "lib/features/settings/settings_about.dart"
    t = p.read_text()
    if "AniAuraPlusScreen" in t:
        print("about: plus tile exists")
        return
    old = """              SettingsTile(
                icon: Icons.favorite_border_rounded,
                title: context.l10n.supportTheApp,
                subtitle: context.l10n.buyMeACoffee,
                onTap: () => _push(const DonateScreen()),
              ),"""
    new = """              SettingsTile(
                icon: Icons.workspace_premium_outlined,
                title: 'AniAura+',
                subtitle: 'No ads, HD preference, extra downloads',
                onTap: () => _push(const AniAuraPlusScreen()),
              ),
              SettingsTile(
                icon: Icons.favorite_border_rounded,
                title: context.l10n.supportTheApp,
                subtitle: context.l10n.buyMeACoffee,
                onTap: () => _push(const DonateScreen()),
              ),"""
    if old not in t:
        raise SystemExit("about: donate tile not found")
    p.write_text(t.replace(old, new, 1))
    print("about: AniAura+ tile added")


def patch_search() -> None:
    p = ROOT / "lib/features/home/search_screen.dart"
    t = p.read_text()
    if "BannerAdSlot" in t:
        print("search: banner exists")
        return
    if "banner_ad_slot.dart" not in t:
        t = t.replace(
            "import '../../core/app_mode.dart';\n",
            "import '../../core/ads/banner_ad_slot.dart';\n"
            "import '../../core/app_mode.dart';\n",
            1,
        )
    old = "    return Scaffold(\n      backgroundColor: AppColors.bg,\n      // bottom: false"
    new = (
        "    return Scaffold(\n"
        "      backgroundColor: AppColors.bg,\n"
        "      bottomNavigationBar: const BannerAdSlot(placement: 'search'),\n"
        "      // bottom: false"
    )
    if old not in t:
        raise SystemExit("search: scaffold marker not found")
    p.write_text(t.replace(old, new, 1))
    print("search: banner added")


def patch_ads_service() -> None:
    p = ROOT / "lib/core/ads/ads_service.dart"
    t = p.read_text()
    if "bannersOnlyDefault" in t:
        print("ads_service: already low-frequency aware")
        return
    # Skip interstitial preload/show when banners-only default is on.
    old = """  @override
  Future<void> preloadInterstitial() async {
    if (!await adsEnabled) return;
"""
    new = """  @override
  Future<void> preloadInterstitial() async {
    if (AdsConfig.bannersOnlyDefault) return;
    if (!await adsEnabled) return;
"""
    if old not in t:
        print("ads_service: preload marker missing — skip")
        return
    t = t.replace(old, new, 1)
    old2 = """  Future<bool> showInterstitialIfReady({String placement = 'default'}) async {
    try {
      if (!await adsEnabled) return false;
"""
    new2 = """  Future<bool> showInterstitialIfReady({String placement = 'default'}) async {
    try {
      if (AdsConfig.bannersOnlyDefault) return false;
      if (!await adsEnabled) return false;
"""
    if old2 in t:
        t = t.replace(old2, new2, 1)
    p.write_text(t)
    print("ads_service: banners-only default enforced")


def main() -> None:
    patch_about()
    patch_search()
    patch_ads_service()


if __name__ == "__main__":
    main()
