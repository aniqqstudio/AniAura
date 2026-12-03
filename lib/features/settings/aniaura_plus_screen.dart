import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/ads/ads_prefs.dart';
import '../../core/di/injector.dart';
import '../../core/plus/crypto_payment_code.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/ui/settings_widgets.dart';
import '../auth/auth_cubit.dart';
import '../auth/auth_screens.dart';

/// AniAura+ — free-tier ads stay low; Plus via test toggle or crypto memo code.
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
  PaymentCodeInfo? _payCode;
  String? _payError;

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

    PaymentCodeInfo? code;
    String? payError;
    final auth = sl.isRegistered<AuthCubit>() ? sl<AuthCubit>().state : null;
    if (auth != null && auth.isLoggedIn && auth.user != null) {
      try {
        code = await CryptoPaymentCode.codeForUser(auth.user!.id);
      } catch (e) {
        payError = '$e';
      }
    }

    if (!mounted) return;
    setState(() {
      _isPlus = isPlus;
      _removeAds = removeAds;
      _preferHd = preferHd;
      _extraDownloads = extra;
      _prioritySources = prio;
      _badge = badge;
      _payCode = code;
      _payError = payError;
      _loading = false;
    });
  }

  Future<void> _setPlus(bool v) async {
    await _prefs.setIsPlus(v);
    await _reload();
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn =
        sl.isRegistered<AuthCubit>() && sl<AuthCubit>().state.isLoggedIn;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: settingsAppBar('AniAura+'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          Text('Go further with Plus', style: AppText.headline),
          const SizedBox(height: 8),
          Text(
            'Free users only see light banners (Home/Search). '
            'No full-screen spam. Never over video.\n\n'
            'Plus unlocks the perks below. No Google Play fee required — '
            'pay with crypto using your unique code, or use the test switch while developing.',
            style: AppText.body.copyWith(
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          SettingsSectionLabel('Included with Plus', first: true),
          SettingsCard(
            children: [
              _perk(Icons.block, 'No ads', 'Banners off completely'),
              _perk(Icons.hd_outlined, 'Prefer HD',
                  'Higher quality when the source allows'),
              _perk(Icons.download_for_offline_outlined, 'Extra downloads',
                  'More parallel downloads'),
              _perk(Icons.bolt_outlined, 'Priority sources',
                  'Prefer healthier sources'),
              _perk(Icons.workspace_premium_outlined, 'Plus badge',
                  'Optional mark on your profile'),
            ],
          ),
          const SizedBox(height: 20),
          SettingsSectionLabel('Pay with crypto (no Play Console)'),
          Text(
            'Each account gets a random payment code. Put that exact code in the '
            'transfer memo/note. Only that account can be upgraded when the code matches — '
            'so random people cannot steal Plus.',
            style: AppText.caption.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: 8),
          SettingsCard(
            children: [
              if (!loggedIn)
                ListTile(
                  leading: Icon(Icons.login, color: AppColors.accent),
                  title: Text('Sign in first', style: AppText.body),
                  subtitle: Text(
                    'Codes are tied to your account',
                    style: AppText.caption,
                  ),
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const LoginScreen(),
                      ),
                    );
                    await _reload();
                  },
                )
              else if (_payCode == null)
                ListTile(
                  title: Text(_payError ?? 'Could not create code',
                      style: AppText.body),
                )
              else ...[
                ListTile(
                  title: Text('Your payment code', style: AppText.body),
                  subtitle: Text(
                    _payCode!.code,
                    style: AppText.headline.copyWith(
                      letterSpacing: 1.2,
                      color: AppColors.accent,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy_rounded),
                    onPressed: () => _copy(_payCode!.code),
                  ),
                ),
                ListTile(
                  title: Text('Valid until', style: AppText.body),
                  subtitle: Text(
                    _payCode!.expiresAt.toLocal().toString().split('.').first,
                    style: AppText.caption,
                  ),
                ),
                ListTile(
                  title: Text('Network / amount', style: AppText.body),
                  subtitle: Text(
                    '${CryptoPaymentCode.networkHint}\n${CryptoPaymentCode.amountHint}',
                    style: AppText.caption,
                  ),
                ),
                ListTile(
                  title: Text('Wallet address', style: AppText.body),
                  subtitle: Text(
                    CryptoPaymentCode.walletAddress.isEmpty
                        ? 'Owner has not published an address yet — ask on Telegram/Discord'
                        : CryptoPaymentCode.walletAddress,
                    style: AppText.caption,
                  ),
                  trailing: CryptoPaymentCode.walletAddress.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.copy_rounded),
                          onPressed: () =>
                              _copy(CryptoPaymentCode.walletAddress),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(
                    'Rules:\n'
                    '• Memo/note MUST be exactly your code\n'
                    '• Wrong memo = no Plus (money may need manual help)\n'
                    '• Code expires in 48 hours — open this screen again for a new one\n'
                    '• After you pay, message support with tx id + code; owner confirms and unlocks',
                    style: AppText.caption.copyWith(height: 1.4),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          SettingsSectionLabel('This device (dev / owner test)'),
          SettingsCard(
            children: [
              if (_loading)
                const ListTile(title: Text('Loading…'))
              else ...[
                SwitchListTile(
                  secondary:
                      Icon(Icons.workspace_premium, color: AppColors.accent),
                  title: Text('AniAura+ on this device', style: AppText.body),
                  subtitle: Text(
                    _isPlus ? 'Plus active' : 'Off',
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
          SettingsSectionLabel('Google login (free)'),
          Text(
            'Google Sign-In does NOT need the \$25 Play Console. '
            'It needs a free Google Cloud OAuth client + Supabase Google provider.\n\n'
            'Send when ready:\n'
            '• Web Client ID\n'
            '• Web Client Secret (Supabase only)\n'
            '• Android Client ID (package com.spyou.watch_app)\n'
            '• SHA-1 of your signing key\n\n'
            'Guide in repo: lib/core/plus/google_auth_setup.md',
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
