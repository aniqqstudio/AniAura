import 'package:flutter/foundation.dart';

/// Ad unit IDs and feature flags.
///
/// Debug builds use Google official **test** units so developers never click real ads.
/// Profile/release builds use AniQQ Studio AdMob units.
class AdsConfig {
  AdsConfig._();

  /// Master switch. Set false to compile out behavior without removing code.
  static const bool enabled = true;

  /// Android AdMob App ID (must match AndroidManifest meta-data).
  static const String androidAppId = kDebugMode
      ? 'ca-app-pub-3940256099942544~3347511713'
      : 'ca-app-pub-3789848201437175~5442456290';

  static const String bannerUnitId = kDebugMode
      ? 'ca-app-pub-3940256099942544/6300978111'
      : 'ca-app-pub-3789848201437175/8040487446';

  static const String interstitialUnitId = kDebugMode
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'ca-app-pub-3789848201437175/2624721262';

  /// Optional rewarded — not configured yet; interstitial id is only a placeholder.
  static const String rewardedUnitId = kDebugMode
      ? 'ca-app-pub-3940256099942544/5224354917'
      : 'ca-app-pub-3789848201437175/2624721262';

  static const Duration interstitialCooldown = Duration(minutes: 3);
  static const int maxInterstitialsPerSession = 4;
  static const Duration postPlayerQuietPeriod = Duration(minutes: 2);
}
