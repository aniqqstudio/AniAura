import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../di/injector.dart';
import 'ads_service.dart';

/// Adaptive banner that collapses to zero height when ads are off or fail.
///
/// Place at the bottom of list screens (home, search, sources) — never over the player.
class BannerAdSlot extends StatefulWidget {
  const BannerAdSlot({super.key, this.placement = 'banner'});

  final String placement;

  @override
  State<BannerAdSlot> createState() => _BannerAdSlotState();
}

class _BannerAdSlotState extends State<BannerAdSlot> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (!sl.isRegistered<AdsService>()) return;
    final ads = sl<AdsService>();
    if (!await ads.adsEnabled) return;
    final unit = ads.bannerUnitId;
    if (unit.isEmpty) return;

    final width = MediaQuery.sizeOf(context).width.truncate();
    final size =
        await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
    if (size == null || !mounted) return;

    final banner = BannerAd(
      adUnitId: unit,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _ad = ad as BannerAd;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner failed (${widget.placement}): $error');
          ad.dispose();
          if (mounted) setState(() => _loaded = false);
        },
      ),
    );
    await banner.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _ad == null) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: SizedBox(
        width: _ad!.size.width.toDouble(),
        height: _ad!.size.height.toDouble(),
        child: AdWidget(ad: _ad!),
      ),
    );
  }
}

// Local helper — avoid importing dart:async in callers just for this file.
void unawaited(Future<void> f) {}
