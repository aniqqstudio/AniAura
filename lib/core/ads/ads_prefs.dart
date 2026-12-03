import 'package:watch_app/core/hive/safe_box.dart';

/// On-device AniAura+ / free-tier preferences.
///
/// Real Play Billing will set [isPlus] from the store; until then the test
/// toggles on the AniAura+ screen drive these flags.
class AdsPrefs {
  static const _boxName = 'ads_prefs';
  static const _removeAdsKey = 'removeAds';
  static const _isPlusKey = 'isPlus';
  static const _preferHdKey = 'preferHd';
  static const _extraDownloadsKey = 'extraDownloads';
  static const _prioritySourcesKey = 'prioritySources';
  static const _badgeKey = 'plusBadge';

  Future<dynamic> _box() => openBoxSafely(_boxName);

  Future<bool> get removeAds async {
    final box = await _box();
    // Plus always implies no ads.
    if (box.get(_isPlusKey) == true) return true;
    return box.get(_removeAdsKey) == true;
  }

  Future<void> setRemoveAds(bool value) async {
    final box = await _box();
    await box.put(_removeAdsKey, value);
  }

  Future<bool> get isPlus async {
    final box = await _box();
    return box.get(_isPlusKey) == true;
  }

  Future<void> setIsPlus(bool value) async {
    final box = await _box();
    await box.put(_isPlusKey, value);
    if (value) await box.put(_removeAdsKey, true);
  }

  Future<bool> get preferHd async {
    final box = await _box();
    return box.get(_preferHdKey) == true || box.get(_isPlusKey) == true;
  }

  Future<void> setPreferHd(bool value) async {
    final box = await _box();
    await box.put(_preferHdKey, value);
  }

  Future<bool> get extraDownloads async {
    final box = await _box();
    return box.get(_extraDownloadsKey) == true || box.get(_isPlusKey) == true;
  }

  Future<void> setExtraDownloads(bool value) async {
    final box = await _box();
    await box.put(_extraDownloadsKey, value);
  }

  Future<bool> get prioritySources async {
    final box = await _box();
    return box.get(_prioritySourcesKey) == true || box.get(_isPlusKey) == true;
  }

  Future<void> setPrioritySources(bool value) async {
    final box = await _box();
    await box.put(_prioritySourcesKey, value);
  }

  Future<bool> get showPlusBadge async {
    final box = await _box();
    return box.get(_badgeKey) != false; // default on when Plus
  }

  Future<void> setShowPlusBadge(bool value) async {
    final box = await _box();
    await box.put(_badgeKey, value);
  }
}
