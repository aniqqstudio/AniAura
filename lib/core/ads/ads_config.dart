import 'package:flutter/foundation.dart';

/// Ad unit IDs and feature flags.
///
/// Replace [androidAppId] / unit IDs with your real AdMob values before release.
/// Debug builds always use Google's official test units so you never click real ads.
class AdsConfig {
  AdsConfig._();

  /// Master switch. Set false to compile out behavior without removing code.
  static const bool enabled = true;

  /// Android AdMob App ID (manifest). Test ID is safe for debug.
  static const String androidAppId = kDebugMode
      ? 'ca-app-pub-3940256099942544~3347511713' // Google sample app id
      : 'ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY'; // TODO: your real app id

  static const String bannerUnitId = kDebugMode
      ? 'ca-app-pub-3940256099942544/6300978111'
      : 'ca-app-pub-XXXXXXXXXXXXXXXX/BBBBBBBBBB'; // TODO

  static const String interstitialUnitId = kDebugMode
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'ca-app-pub-XXXXXXXXXXXXXXXX/IIIIIIIIII'; // TODO

  static const String rewardedUnitId = kDebugMode
      ? 'ca-app-pub-3940256099942544/5224354917'
      : 'ca-app-pub-XXXXXXXXXXXXXXXX/RRRRRRRRRR'; // TODO

  /// Minimum gap between interstitials (session).
  static const Duration interstitialCooldown = Duration(minutes: 3);

  /// Max interstitials per app session.
  static const int maxInterstitialsPerSession = 4;

  /// Don't show any interstitial within this time after a player open.
  static const Duration postPlayerQuietPeriod = Duration(minutes: 2);
}
