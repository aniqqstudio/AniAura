import 'package:flutter/material.dart';

import '../../core/ads/ads_prefs.dart';
import '../../core/di/injector.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/ui/settings_widgets.dart';

/// AniAura+ / ads preferences.
///
/// Real card / Play Billing / crypto checkout is not wired yet — this screen
/// documents the plan and lets you toggle **Remove ads** locally for testing.
class AniAuraPlusScreen extends StatefulWidget {
  const AniAuraPlusScreen({super.key});

  @override
  State<AniAuraPlusScreen> createState() => _AniAuraPlusScreenState();
}

class _AniAuraPlusScreenState extends State<AniAuraPlusScreen> {
  final _prefs = AdsPrefs();
  bool _removeAds = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _prefs.removeAds.then((v) {
      if (mounted) setState(() {
            _removeAds = v;
            _loading = false;
          });
    });
  }

  Future<void> _setRemoveAds(bool value) async {
    await _prefs.setRemoveAds(value);
    if (mounted) setState(() => _removeAds = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: settingsAppBar('AniAura+'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('Support & ad-free', style: AppText.headline),
          const SizedBox(height: 8),
          Text(
            'Free AniAura may show banners on Home/Search and occasional '
            'full-screen ads between screens — never over video.\n\n'
            'AniAura+ removes ads. Payments will use:\n'
            '• Google Play Billing (cards, Play balance) when on Play\n'
            '• Optional Stripe / crypto later for sideload builds\n\n'
            'Unlock is stored on-device today; cloud restore of entitlement '
            'comes with the real store integration.',
            style: AppText.body.copyWith(color: AppColors.textSecondary, height: 1.45),
          ),
          const SizedBox(height: 20),
          SettingsCard(
            children: [
              if (_loading)
                const ListTile(
                  title: Text('Loading…'),
                )
              else
                SwitchListTile(
                  secondary: Icon(Icons.workspace_premium_outlined,
                      color: AppColors.accent),
                  title: Text('Remove ads', style: AppText.body),
                  subtitle: Text(
                    _removeAds
                        ? 'Ads are off on this device'
                        : 'Test toggle — real purchase flow later',
                    style: AppText.caption,
                  ),
                  value: _removeAds,
                  activeColor: AppColors.accent,
                  onChanged: _setRemoveAds,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
