part of 'AniAura_sources_screen.dart';

class _ZTvView extends StatelessWidget {
  const _ZTvView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(context.l10n.aniAuraProviders, style: AppText.barTitle),
        leading: const TvBackButton(),
      ),
      body: Center(
        child: Text(context.l10n.installed, style: AppText.body),
      ),
    );
  }
}

class _ZNsfwBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0x33FF5252),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        'NSFW',
        style: AppText.caption.copyWith(
          color: const Color(0xFFFF5252),
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
