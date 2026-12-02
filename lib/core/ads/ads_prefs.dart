import 'package:watch_app/core/hive/safe_box.dart';

/// Persists "remove ads" / premium style flags.
class AdsPrefs {
  static const _boxName = 'ads_prefs';
  static const _removeAdsKey = 'removeAds';

  Future<bool> get removeAds async {
    final box = await openBoxSafely(_boxName);
    return box.get(_removeAdsKey) == true;
  }

  Future<void> setRemoveAds(bool value) async {
    final box = await openBoxSafely(_boxName);
    await box.put(_removeAdsKey, value);
  }
}
