/// Ad unit IDs and low-frequency policy.
///
/// Production AdMob units always (including debug/nightly). Test units were
/// confusing beta testers with "Test Ad" banners.
class AdsConfig {
  AdsConfig._();

  static const bool enabled = true;

  /// Free tier: banners only by default (no full-screen spam).
  static const bool bannersOnlyDefault = true;

  static const String androidAppId = 'ca-app-pub-3789848201437175~5442456290';

  static const String bannerUnitId =
      'ca-app-pub-3789848201437175/8040487446';

  static const String interstitialUnitId =
      'ca-app-pub-3789848201437175/2624721262';

  static const String rewardedUnitId =
      'ca-app-pub-3940256099942544/5224354917';

  static const Duration interstitialCooldown = Duration(minutes: 12);
  static const int maxInterstitialsPerSession = 1;
  static const Duration postPlayerQuietPeriod = Duration(minutes: 8);
}
