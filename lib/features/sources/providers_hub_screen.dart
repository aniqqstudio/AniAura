import 'dart:io';

import 'package:flutter/material.dart';
import '../../core/ui/settings_widgets.dart';

import '../../core/app_mode.dart';
import '../../core/di/injector.dart';
import '../../core/lnreader/lnreader_manager.dart';
import '../../core/mangayomi/mangayomi_manager.dart';
import '../../core/mihon/mihon_manager.dart';
import '../../core/models/provider_info.dart';
import '../../core/provider/cloudstream_provider.dart';
import '../../core/provider/provider_manager.dart';
import '../../core/provider/provider_registry.dart';
import '../../core/stremio/stremio_manager.dart';
import '../../core/stremio/stremio_ref.dart';
import '../../core/provider/provider_repo_registry.dart';
import '../../core/state/active_source_cubit.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/tv/tv_back_button.dart';
import '../../core/tv/tv_list_focusable.dart';
import '../../core/ui/source_switcher.dart';
import 'aniyomi_sources_screen.dart';
import 'bloc/sources_state.dart';
import 'cloudstream_sources_screen.dart';
import 'stremio_sources_screen.dart';
import 'lnreader_sources_screen.dart';
import 'mangayomi_sources_screen.dart';
import 'mihon_sources_screen.dart';
import 'AniAura_sources_screen.dart';
import '../../l10n/l10n.dart';

const Widget _kChevron = Icon(
  Icons.chevron_right_rounded,
  color: AppColors.textTertiary,
  size: 22,
);

const _csBlue = Color(0xFF4D9DFF);
const _aniGreen = Color(0xFF4DD68C);

/// Providers hub — lists the provider ecosystems.
class ProvidersHubScreen extends StatefulWidget {
  const ProvidersHubScreen({super.key});

  @override
  State<ProvidersHubScreen> createState() => _ProvidersHubScreenState();
}

class _ProvidersHubScreenState extends State<ProvidersHubScreen> {
  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isTv = sl<AppMode>().isTv;
    final AniAuraCount = sl<ProviderRegistry>().getAll().length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(context.l10n.providers, style: AppText.barTitle),
        leading: isTv ? const TvBackButton() : null,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _EcoRow(
            icon: Icons.dns_rounded,
            title: context.l10n.aniAura,
            desc: 'Built-in JS providers',
            info: '$AniAuraCount sources',
            active: false,
            updateCount: 0,
            onTap: () => _open(const AniAuraSourcesScreen()),
          ),
          if (Platform.isAndroid) ...[
            const SizedBox(height: 12),
            _EcoRow(
              icon: Icons.extension_rounded,
              title: 'CloudStream',
              desc: 'Android streaming extensions',
              info: '',
              active: false,
              updateCount: 0,
              onTap: () => _open(const CloudStreamSourcesScreen()),
            ),
          ],
        ],
      ),
    );
  }
}

class _EcoRow extends StatelessWidget {
  const _EcoRow({
    required this.icon,
    required this.title,
    required this.desc,
    required this.info,
    required this.active,
    required this.updateCount,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String desc;
  final String info;
  final bool active;
  final int updateCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: AppColors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.headline),
                    Text(desc, style: AppText.caption),
                    if (info.isNotEmpty) Text(info, style: AppText.caption),
                  ],
                ),
              ),
              _kChevron,
            ],
          ),
        ),
      ),
    );
  }
}
