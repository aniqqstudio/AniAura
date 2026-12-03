import 'package:flutter/foundation.dart';

/// Ad unit IDs and low-frequency policy.
///
/// Free users should rarely see full-screen ads. Banners are subtle;
/// interstitials are capped hard so people are not interrupted while browsing.
class AdsConfig {
  AdsConfig._();

  static const bool enabled = true;

  /// When true, free tier never auto-shows interstitials (banners only).
  /// Safer UX; turn false only if you intentionally want rare full-screens.
  static const bool bannersOnlyDefault = true;

  static const String androidAppId = kDebugMode
      ? 'ca-app-pub-3940256099942544~3347511713'
      : 'ca-app-pub-3789848201437175~5442456290';

  static const String bannerUnitId = kDebugMode
      ? 'ca-app-pub-3940256099942544/6300978111'
      : 'ca-app-pub-3789848201437175/8040487446';

  static const String interstitialUnitId = kDebugMode
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'ca-app-pub-3789848201437175/2624721262';

  static const String rewardedUnitId =
      'ca-app-pub-3940256099942544/5224354917';

  /// Long gap between full-screen ads (if interstitials are ever enabled).
  static const Duration interstitialCooldown = Duration(minutes: 12);

  /// At most one full-screen ad per app session when interstitials are on.
  static const int maxInterstitialsPerSession = 1;

  /// No ads for a long time after watching something.
  static const Duration postPlayerQuietPeriod = Duration(minutes: 8);
}
