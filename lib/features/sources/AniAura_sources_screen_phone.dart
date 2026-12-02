part of 'AniAura_sources_screen.dart';

class _ZPhoneView extends StatefulWidget {
  const _ZPhoneView({
    this.openToRepos = false,
    this.scopeToReading = false,
  });

  final bool openToRepos;
  final bool scopeToReading;

  @override
  State<_ZPhoneView> createState() => _ZPhoneViewState();
}

class _ZPhoneViewState extends State<_ZPhoneView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.openToRepos ? 1 : 0,
    );
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(
          widget.scopeToReading
              ? 'Manga & Novel providers'
              : context.l10n.aniAuraProviders,
          style: AppText.barTitle,
        ),
        bottom: sourcesTabBar(
          [
            context.l10n.installed,
            context.l10n.repositories,
            'Updates',
          ],
          controller: _tabs,
        ),
      ),
      floatingActionButton: sourcesFab(
        onPressed: () {},
        label: context.l10n.addAniAuraRepo,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: SourcesSearchField(
              controller: _searchCtrl,
              onChanged: (q) => setState(() => _query = q),
            ),
          ),
          const LockedSourcesBanner(),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                Center(child: Text(context.l10n.installed, style: AppText.body)),
                Center(child: Text(context.l10n.repositories, style: AppText.body)),
                const Center(child: Text('Updates')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
