import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../app_mode.dart';
import '../di/injector.dart';
import 'ads_config.dart';
import 'ads_prefs.dart';

/// Optimized ad facade: one place for policy, cooldown, premium, and TV guards.
///
/// Swap [AdMobAdsService] for another network later without touching UI call sites.
abstract class AdsService {
  Future<void> init();

  /// True when banners/interstitials may be requested.
  Future<bool> get adsEnabled;

  /// Preload interstitial (call after home is interactive).
  Future<void> preloadInterstitial();

  /// Show interstitial if cooldown / caps allow. Never throws.
  Future<bool> showInterstitialIfReady({String placement = 'default'});

  /// Mark that the user entered the player (suppresses ads for a quiet period).
  void onPlayerOpened();

  /// Banner unit id for [BannerAdSlot].
  String get bannerUnitId;
}

/// No-op implementation for TV, tests, or when ads are compiled off.
class NoOpAdsService implements AdsService {
  @override
  Future<void> init() async {}

  @override
  Future<bool> get adsEnabled async => false;

  @override
  Future<void> preloadInterstitial() async {}

  @override
  Future<bool> showInterstitialIfReady({String placement = 'default'}) async =>
      false;

  @override
  void onPlayerOpened() {}

  @override
  String get bannerUnitId => '';
}

class AdMobAdsService implements AdsService {
  AdMobAdsService({AdsPrefs? prefs}) : _prefs = prefs ?? AdsPrefs();

  final AdsPrefs _prefs;

  bool _initialized = false;
  InterstitialAd? _interstitial;
  DateTime? _lastInterstitialAt;
  DateTime? _playerOpenedAt;
  int _interstitialsThisSession = 0;
  bool _loadingInterstitial = false;

  @override
  String get bannerUnitId => AdsConfig.bannerUnitId;

  @override
  Future<void> init() async {
    if (!AdsConfig.enabled || _initialized) return;
    try {
      if (sl.isRegistered<AppMode>() && sl<AppMode>().isTv) {
        _initialized = true;
        return;
      }
      await MobileAds.instance.initialize();
      // Optional: limit volume of ad processes on low-end devices.
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          tagForChildDirectedTreatment: TagForChildDirectedTreatment.unspecified,
          testDeviceIds: kDebugMode ? const ['TEST_DEVICE_ID_HERE'] : const [],
        ),
      );
      _initialized = true;
      // Warm interstitial in the background; don't block startup.
      unawaited(preloadInterstitial());
    } catch (e, st) {
      debugPrint('AdsService.init failed: $e\n$st');
      _initialized = true; // fail open — app keeps working without ads
    }
  }

  @override
  Future<bool> get adsEnabled async {
    if (!AdsConfig.enabled) return false;
    if (sl.isRegistered<AppMode>() && sl<AppMode>().isTv) return false;
    if (await _prefs.removeAds) return false;
    return true;
  }

  @override
  void onPlayerOpened() {
    _playerOpenedAt = DateTime.now();
  }

  bool _withinQuietPeriod() {
    final t = _playerOpenedAt;
    if (t == null) return false;
    return DateTime.now().difference(t) < AdsConfig.postPlayerQuietPeriod;
  }

  bool _cooldownOk() {
    final last = _lastInterstitialAt;
    if (last == null) return true;
    return DateTime.now().difference(last) >= AdsConfig.interstitialCooldown;
  }

  @override
  Future<void> preloadInterstitial() async {
    if (AdsConfig.bannersOnlyDefault) return;
    if (!await adsEnabled) return;
    if (_interstitial != null || _loadingInterstitial) return;
    _loadingInterstitial = true;
    try {
      await InterstitialAd.load(
        adUnitId: AdsConfig.interstitialUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitial = ad;
            _loadingInterstitial = false;
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (ad) {
                ad.dispose();
                _interstitial = null;
                unawaited(preloadInterstitial());
              },
              onAdFailedToShowFullScreenContent: (ad, err) {
                debugPrint('Interstitial show failed: $err');
                ad.dispose();
                _interstitial = null;
                unawaited(preloadInterstitial());
              },
            );
          },
          onAdFailedToLoad: (err) {
            debugPrint('Interstitial load failed: $err');
            _loadingInterstitial = false;
            _interstitial = null;
          },
        ),
      );
    } catch (e) {
      _loadingInterstitial = false;
      debugPrint('preloadInterstitial: $e');
    }
  }

  @override
  Future<bool> showInterstitialIfReady({String placement = 'default'}) async {
    try {
      if (AdsConfig.bannersOnlyDefault) return false;
      if (!await adsEnabled) return false;
      if (_withinQuietPeriod()) return false;
      if (!_cooldownOk()) return false;
      if (_interstitialsThisSession >= AdsConfig.maxInterstitialsPerSession) {
        return false;
      }
      final ad = _interstitial;
      if (ad == null) {
        unawaited(preloadInterstitial());
        return false;
      }
      _interstitial = null;
      _lastInterstitialAt = DateTime.now();
      _interstitialsThisSession++;
      await ad.show();
      return true;
    } catch (e) {
      debugPrint('showInterstitialIfReady: $e');
      return false;
    }
  }
}

/// Factory used by DI.
AdsService createAdsService() {
  if (!AdsConfig.enabled) return NoOpAdsService();
  try {
    if (sl.isRegistered<AppMode>() && sl<AppMode>().isTv) {
      return NoOpAdsService();
    }
  } catch (_) {}
  return AdMobAdsService();
}
