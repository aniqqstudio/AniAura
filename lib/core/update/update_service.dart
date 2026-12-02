import 'dart:io';
import '../hive/safe_box.dart';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:hive/hive.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

/// A newer release found on GitHub (or the Codeberg backup).
class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.notes,
    required this.apkUrl,
    required this.assetName,
    required this.apkSize,
    this.isPrerelease = false,
  });

  final String version;
  final String notes;
  final String apkUrl;
  final String assetName;
  final int apkSize;
  final bool isPrerelease;
}

/// In-app updater: checks public GitHub Releases, downloads the APK, and hands
/// it to the Android package installer. The repo is public, so no token is needed.
class UpdateService {
  static const String _repo = 'aniqqstudio/AniAura';
  // GitHub first, Codeberg as a backup if GitHub is unreachable.
  static const List<String> _latestUrls = [
    'https://api.github.com/repos/$_repo/releases/latest',
  ];
  static const List<String> _releasesUrls = [
    'https://api.github.com/repos/$_repo/releases?per_page=10',
  ];
  static const String _boxName = 'updates';
  static const String _skipKey = 'skippedVersion';
  static const String _betaKey = 'betaOptIn';

  UpdateService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  /// Query GitHub for the latest release. Returns an [UpdateInfo] when it is
  /// newer than the installed version (and, when [respectSkip] is true, not the
  /// version the user chose to skip). Returns null on no-update or any error.
  Future<UpdateInfo?> checkForUpdate({bool respectSkip = false}) async {
    try {
      final beta = await betaOptIn();
      final release = beta
          ? await _newestBetaRelease()
          : await _latestStableRelease();
      if (release == null) return null;

      final rawTag = ((release['tag_name'] as String?) ?? '').trim();
      if (rawTag.isEmpty) return null;
      final version = rawTag.replaceFirst(RegExp(r'^v'), '');
      final pkg = await PackageInfo.fromPlatform();
      if (compareVersions(version, pkg.version) <= 0) return null;
      if (respectSkip) {
        final skipped = await _skippedVersion();
        if (skipped == version) return null;
      }

      final assets = (release['assets'] as List?) ?? const [];
      Map<String, dynamic>? apk;
      for (final a in assets) {
        if (a is! Map) continue;
        final name = (a['name'] as String?) ?? '';
        if (name.endsWith('.apk')) {
          apk = Map<String, dynamic>.from(a);
          break;
        }
      }
      if (apk == null) return null;
      final url = (apk['browser_download_url'] as String?) ?? '';
      if (url.isEmpty) return null;

      return UpdateInfo(
        version: version,
        notes: (release['body'] as String?) ?? '',
        apkUrl: url,
        assetName: (apk['name'] as String?) ?? 'update.apk',
        apkSize: (apk['size'] as num?)?.toInt() ?? 0,
        isPrerelease: release['prerelease'] == true,
      );
    } catch (_) {
      return null;
    }
  }

  Future<String> currentVersion() async {
    final pkg = await PackageInfo.fromPlatform();
    return pkg.version;
  }

  Future<T?> getFirst<T>(List<String> urls) async {
    Object? last;
    for (final url in urls) {
      try {
        final res = await _dio.get<T>(
          url,
          options: Options(headers: {'Accept': 'application/vnd.github+json'}),
        );
        return res.data;
      } catch (e) {
        last = e;
      }
    }
    return null;
  }

  Future<Map<String, dynamic>?> _latestStableRelease() async {
    return getFirst<Map<String, dynamic>>(_latestUrls);
  }

  Future<Map<String, dynamic>?> _newestBetaRelease() async {
    final list = await getFirst<List<dynamic>>(_releasesUrls);
    if (list == null) return null;
    Map<String, dynamic>? best;
    String bestVer = '';
    for (final item in list) {
      if (item is! Map) continue;
      if (item['draft'] == true) continue;
      final tag =
          ((item['tag_name'] as String?) ?? '').replaceFirst(RegExp(r'^v'), '');
      if (tag.isEmpty) continue;
      if (best == null || compareVersions(tag, bestVer) > 0) {
        best = Map<String, dynamic>.from(item);
        bestVer = tag;
      }
    }
    return best;
  }

  /// Download the APK. [onProgress] receives 0.0–1.0.
  Future<File> downloadApk(
    String url, {
    int expectedSize = 0,
    void Function(double progress)? onProgress,
  }) async {
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/AniAura-update.apk';
    final file = File(path);
    if (await file.exists()) await file.delete();
    await _dio.download(
      url,
      path,
      onReceiveProgress: (received, total) {
        if (total > 0) onProgress?.call(received / total);
      },
    );
    if (expectedSize > 0) {
      final actual = await file.length();
      if (actual != expectedSize) {
        await file.delete();
        throw Exception(
          'Download incomplete ($actual/$expectedSize bytes) — please retry.',
        );
      }
    }
    return file;
  }

  Future<bool> installApk(File apk) async {
    if (Platform.isAndroid) {
      final status = await Permission.requestInstallPackages.request();
      if (!status.isGranted) return false;
    }
    final res = await OpenFilex.open(
      apk.path,
      type: 'application/vnd.android.package-archive',
    );
    return res.type == ResultType.done;
  }

  Future<void> skipVersion(String version) async {
    final box = await openBoxSafely(_boxName);
    await box.put(_skipKey, version);
  }

  Future<String?> _skippedVersion() async {
    final box = await openBoxSafely(_boxName);
    return box.get(_skipKey) as String?;
  }

  Future<bool> betaOptIn() async {
    final box = await openBoxSafely(_boxName);
    return box.get(_betaKey) == true;
  }

  Future<void> setBetaOptIn(bool value) async {
    final box = await openBoxSafely(_boxName);
    await box.put(_betaKey, value);
  }

  static int compareVersions(String a, String b) {
    List<int> parts(String v) => v
        .split(RegExp(r'[^0-9]+'))
        .where((s) => s.isNotEmpty)
        .map((s) => int.tryParse(s) ?? 0)
        .toList();
    final pa = parts(a);
    final pb = parts(b);
    final n = pa.length > pb.length ? pa.length : pb.length;
    for (var i = 0; i < n; i++) {
      final x = i < pa.length ? pa[i] : 0;
      final y = i < pb.length ? pb[i] : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }
}
