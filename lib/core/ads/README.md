# Ads (optimized)

## What you get
- `AdsService` — single API for banner unit id, interstitial, premium, TV off
- `AdMobAdsService` / `NoOpAdsService` — swap networks later without UI changes
- Frequency caps (3 min cooldown, max 4 interstitials / session)
- Quiet period after player open (2 min)
- Fail-open: ad errors never crash the app
- Debug builds use **Google test unit IDs** only

## Wire-up (once)

1. `pubspec.yaml` — already add:
   ```yaml
   google_mobile_ads: ^5.3.1
   ```
2. `AndroidManifest.xml` inside `<application>`:
   ```xml
   <meta-data
       android:name="com.google.android.gms.ads.APPLICATION_ID"
       android:value="ca-app-pub-3940256099942544~3347511713"/>
   ```
   Replace with your real App ID for release.
3. In `injector` after `AppMode` is registered:
   ```dart
   sl.registerSingleton<AdsService>(createAdsService());
   ```
4. After app bootstrap (post-splash):
   ```dart
   await sl<AdsService>().init();
   ```
5. Home / search scaffold bottom:
   ```dart
   bottomNavigationBar: const BannerAdSlot(placement: 'home'),
   ```
6. After navigating to player:
   ```dart
   sl<AdsService>().onPlayerOpened();
   ```
7. Optional interstitial on leaving detail (not on every tap):
   ```dart
   await sl<AdsService>().showInterstitialIfReady(placement: 'detail_exit');
   ```

## Production
Edit `ads_config.dart` TODOs with real AdMob App ID + unit IDs.
Set `AdsPrefs.setRemoveAds(true)` when a subscription is active.
