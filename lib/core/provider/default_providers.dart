import 'package:flutter/foundation.dart';

import '../di/injector.dart';
import 'provider_registry.dart';
import 'provider_repo_registry.dart';

/// Default JS streaming repo (same pack documented for Zangetsu).
///
/// Users can remove it or add more repos later. Without a seed, first-time
/// installs show "No sources installed" and Play fails — a bad first run.
const String kDefaultProviderRepoUrl =
    'https://raw.githubusercontent.com/Spyou/zangetsu-providers/main/index.json';

/// If the device has zero installed providers, add the default repo and
/// install every non-NSFW source from it. Safe to call every launch (no-op
/// when sources already exist).
Future<void> seedDefaultProvidersIfNeeded() async {
  if (!sl.isRegistered<ProviderRegistry>() ||
      !sl.isRegistered<ProviderReposRegistry>()) {
    return;
  }
  final registry = sl<ProviderRegistry>();
  final repos = sl<ProviderReposRegistry>();

  // Already set up (user or previous seed).
  if (registry.getAllInstalled().isNotEmpty) return;

  try {
    debugPrint('[default_providers] seeding $kDefaultProviderRepoUrl');
    final repo = await repos.fetchAndCache(kDefaultProviderRepoUrl);
    var ok = 0;
    for (final s in repo.sources) {
      if (s.nsfw) continue;
      try {
        final fileUrl = repos.resolveFileUrl(repo, s);
        final logo = ProviderReposRegistry.resolveLogoUrl(repo, s) ?? '';
        await registry.install(
          sourceId: s.id,
          fileUrl: fileUrl,
          repoUrl: repo.url,
          displayName: s.name,
          version: s.version,
          logoUrl: logo,
        );
        ok++;
      } catch (e) {
        debugPrint('[default_providers] skip ${s.id}: $e');
      }
    }
    debugPrint('[default_providers] installed $ok sources');
  } catch (e, st) {
    debugPrint('[default_providers] seed failed: $e\n$st');
  }
}
