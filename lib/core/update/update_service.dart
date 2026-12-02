import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppUpdate {
  const AppUpdate({
    required this.version,
    required this.tagName,
    required this.apkUrl,
    required this.body,
  });
  final String version;
  final String tagName;
  final String apkUrl;
  final String body;
}

class UpdateService {
  UpdateService(this._dio);
  final Dio _dio;

  static const _repo = 'aniqqstudio/AniAura';
  static const String _latestUrl =
      'https://api.github.com/repos/$_repo/releases/latest';
  static const String _releasesUrl =
      'https://api.github.com/repos/$_repo/releases?per_page=10';

  Future<T?> getFirst<T>(List<String> urls) async {
    Object? last;
    for (final url in urls) {
      try {
        final res = await _dio.get<T>(
          url,
          options: Options(
            headers: {'Accept': 'application/vnd.github+json'},
          ),
        );
        return res.data;
      } catch (e) {
        last = e;
      }
    }
    if (last != null) {
      // ignore: avoid_print
      print('UpdateService getFirst failed: $last');
    }
    return null;
  }

  Future<Map<String, dynamic>?> fetchLatestRelease() async {
    return getFirst<Map<String, dynamic>>([_latestUrl]);
  }

  Future<List<dynamic>?> fetchReleases() async {
    final list = await getFirst<List<dynamic>>([_releasesUrl]);
    return list;
  }

  Future<AppUpdate?> checkForUpdate() async {
    final info = await PackageInfo.fromPlatform();
    final current = info.version;
    final latest = await fetchLatestRelease();
    if (latest == null) return null;
    final tag = (latest['tag_name'] as String?) ?? '';
    final version = tag.replaceFirst(RegExp(r'^v'), '');
    if (version.isEmpty || version == current) return null;
    final assets = (latest['assets'] as List?) ?? const [];
    String? apk;
    for (final a in assets) {
      if (a is Map && (a['name'] as String?)?.endsWith('.apk') == true) {
        apk = a['browser_download_url'] as String?;
        break;
      }
    }
    if (apk == null) return null;
    return AppUpdate(
      version: version,
      tagName: tag,
      apkUrl: apk,
      body: (latest['body'] as String?) ?? '',
    );
  }
}
