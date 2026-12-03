import 'package:flutter/material.dart';

import '../../core/ads/ads_prefs.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/ui/settings_widgets.dart';

/// AniAura+ membership screen (local prefs until Play Billing is live).
class AniAuraPlusScreen extends StatefulWidget {
  const AniAuraPlusScreen({super.key});

  @override
  State<AniAuraPlusScreen> createState() => _AniAuraPlusScreenState();
}

class _AniAuraPlusScreenState extends State<AniAuraPlusScreen> {
  final _prefs = AdsPrefs();
  bool _loading = true;
  bool _isPlus = false;
  bool _removeAds = false;
  bool _preferHd = false;
  bool _extraDownloads = false;
  bool _prioritySources = false;
  bool _badge = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final isPlus = await _prefs.isPlus;
    final removeAds = await _prefs.removeAds;
    final preferHd = await _prefs.preferHd;
    final extra = await _prefs.extraDownloads;
    final prio = await _prefs.prioritySources;
    final badge = await _prefs.showPlusBadge;
    if (!mounted) return;
    setState(() {
      _isPlus = isPlus;
      _removeAds = removeAds;
      _preferHd = preferHd;
      _extraDownloads = extra;
      _prioritySources = prio;
      _badge = badge;
      _loading = false;
    });
  }

  Future<void> _setPlus(bool v) async {
    await _prefs.setIsPlus(v);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: settingsAppBar('AniAura+'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          Text('Go further with Plus', style: AppText.headline),
          const SizedBox(height: 8),
          Text(
            'Free AniAura keeps ads gentle: banners only on Home/Search, '
            'almost never a full-screen ad, and never over video.\n\n'
            'AniAura+ is for people who want the app quieter and a bit sharper.',
            style: AppText.body.copyWith(
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          SettingsSectionLabel('Included with Plus', first: true),
          SettingsCard(
            children: [
              _perk(
                Icons.block_flipped,
                'No ads',
                'Banners and full-screen ads stay off',
              ),
              _perk(
                Icons.hd_outlined,
                'Prefer higher quality',
                'Remember HD / higher stream when sources allow',
              ),
              _perk(
                Icons.download_for_offline_outlined,
                'Extra download slots',
                'More parallel downloads when the queue is busy',
              ),
              _perk(
                Icons.bolt_outlined,
                'Source priority hints',
                'Prefer healthier sources when resolving streams',
              ),
              _perk(
                Icons.workspace_premium_outlined,
                'Plus badge',
                'Optional mark on your profile face in the app',
              ),
            ],
          ),
          const SizedBox(height: 16),
          SettingsSectionLabel('This device (test)'),
          Text(
            'Real Google Play purchase is not connected yet. '
            'These switches only unlock Plus features on this phone for design/testing.',
            style: AppText.caption.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            children: [
              if (_loading)
                const ListTile(title: Text('Loading…'))
              else ...[
                SwitchListTile(
                  secondary: Icon(Icons.workspace_premium,
                      color: AppColors.accent),
                  title: Text('AniAura+ on this device', style: AppText.body),
                  subtitle: Text(
                    _isPlus ? 'Plus perks active' : 'Off — free / low-ads mode',
                    style: AppText.caption,
                  ),
                  value: _isPlus,
                  activeColor: AppColors.accent,
                  onChanged: _setPlus,
                ),
                SwitchListTile(
                  secondary: Icon(Icons.ad_units_outlined,
                      color: AppColors.textSecondary),
                  title: Text('Remove ads only', style: AppText.body),
                  subtitle: Text(
                    _removeAds ? 'Ads hidden' : 'Follow free-tier ad rules',
                    style: AppText.caption,
                  ),
                  value: _removeAds,
                  activeColor: AppColors.accent,
                  onChanged: _isPlus
                      ? null
                      : (v) async {
                          await _prefs.setRemoveAds(v);
                          await _reload();
                        },
                ),
                SwitchListTile(
                  secondary: Icon(Icons.hd_outlined,
                      color: AppColors.textSecondary),
                  title: Text('Prefer HD', style: AppText.body),
                  value: _preferHd,
                  activeColor: AppColors.accent,
                  onChanged: (v) async {
                    await _prefs.setPreferHd(v);
                    await _reload();
                  },
                ),
                SwitchListTile(
                  secondary: Icon(Icons.download_outlined,
                      color: AppColors.textSecondary),
                  title: Text('Extra downloads', style: AppText.body),
                  value: _extraDownloads,
                  activeColor: AppColors.accent,
                  onChanged: (v) async {
                    await _prefs.setExtraDownloads(v);
                    await _reload();
                  },
                ),
                SwitchListTile(
                  secondary: Icon(Icons.bolt_outlined,
                      color: AppColors.textSecondary),
                  title: Text('Priority sources', style: AppText.body),
                  value: _prioritySources,
                  activeColor: AppColors.accent,
                  onChanged: (v) async {
                    await _prefs.setPrioritySources(v);
                    await _reload();
                  },
                ),
                SwitchListTile(
                  secondary: Icon(Icons.badge_outlined,
                      color: AppColors.textSecondary),
                  title: Text('Show Plus badge', style: AppText.body),
                  value: _badge,
                  activeColor: AppColors.accent,
                  onChanged: (v) async {
                    await _prefs.setShowPlusBadge(v);
                    await _reload();
                  },
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          SettingsSectionLabel('How real payment will work'),
          Text(
            '1. You create a Google Play developer account.\n'
            '2. In Play Console you add the app and a product like '
            'aniaura_plus_monthly.\n'
            '3. In the app we add the in_app_purchase package and a buy button.\n'
            '4. Google handles card / Play balance — you never see the card.\n'
            '5. After purchase, Play tells the app “owned” → we set Plus on.\n\n'
            'Sideload builds can later use Stripe (card) or a crypto payment '
            'link; those need a small server webhook. Not required for the first version.',
            style: AppText.body.copyWith(
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _perk(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: AppColors.accent),
      title: Text(title, style: AppText.body),
      subtitle: Text(subtitle, style: AppText.caption),
    );
  }
}
