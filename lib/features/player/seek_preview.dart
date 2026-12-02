import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Generates Netflix/CloudStream-style scrub-preview frames.
class SeekPreview {
  final String uri;
  final Map<String, String>? headers;
  final bool local;

  static const MethodChannel _localCh = MethodChannel('AniAura/seek_preview');
  static const MethodChannel _nativeCh = MethodChannel('AniAura/keyframe_thumbs');

  final ValueNotifier<Uint8List?> frame = ValueNotifier<Uint8List?>(null);
  final ValueNotifier<bool> timedOut = ValueNotifier<bool>(false);
  Timer? _giveUpTimer;
  static const _giveUpDelay = Duration(seconds: 5);

  SeekPreview({required this.uri, this.headers, required this.local}) {
    frame.addListener(() {
      if (frame.value != null) timedOut.value = false;
    });
  }

  bool _disposed = false;
  bool _busy = false;
  Duration? _pending;
  Duration? _latestOnlineTarget;
  static const _intervalMs = 2000;
  static const _cacheLimit = 48;
  final _onlineFrames = <Duration, Uint8List>{};
  final _warmTargets = <Duration>[];
  Timer? _prefetch;

  Duration _samplePosition(Duration pos) =>
      Duration(milliseconds: pos.inMilliseconds ~/ _intervalMs * _intervalMs);

  void warm(Duration pos, {Duration duration = Duration.zero, bool Function()? isBuffering}) {
    if (_disposed || local || duration <= Duration.zero) return;
    final sample = _samplePosition(pos);
    for (final t in [sample - const Duration(milliseconds: 2000), sample, sample + const Duration(milliseconds: 2000)]) {
      if (t >= Duration.zero && t <= duration && !_onlineFrames.containsKey(t) && !_warmTargets.contains(t)) {
        _warmTargets.add(t);
      }
    }
    _kick(isBuffering: isBuffering);
  }

  void request(Duration at, {bool Function()? isBuffering}) {
    if (_disposed) return;
    final target = local ? at : _samplePosition(at);
    _latestOnlineTarget = target;
    _pending = target;
    _giveUpTimer?.cancel();
    timedOut.value = false;
    _giveUpTimer = Timer(_giveUpDelay, () {
      if (!_disposed && frame.value == null) timedOut.value = true;
    });
    if (!local && _onlineFrames.containsKey(target)) {
      frame.value = _onlineFrames[target];
      timedOut.value = false;
      _giveUpTimer?.cancel();
      return;
    }
    _kick(isBuffering: isBuffering);
  }

  void _showNearest(Duration latest) {
    if (_onlineFrames.containsKey(latest)) {
      frame.value = _onlineFrames[latest];
      return;
    }
    Duration? best;
    var bestDist = 1 << 30;
    for (final k in _onlineFrames.keys) {
      final d = (k.inMilliseconds - latest.inMilliseconds).abs();
      if (d < bestDist) {
        bestDist = d;
        best = k;
      }
    }
    if (best != null) frame.value = _onlineFrames[best];
  }

  Future<void> _kick({bool Function()? isBuffering}) async {
    if (_busy || _disposed) return;
    _busy = true;
    try {
      while (!_disposed && (_pending != null || _warmTargets.isNotEmpty)) {
        final interactive = _pending != null;
        if (!interactive && isBuffering?.call() == true) break;
        final target = _pending ?? _warmTargets.removeAt(0);
        _pending = null;
        if (local) {
          await _localFrame(target);
        } else {
          final bytes = _onlineFrames[target] ?? await _nativeFrame(target);
          if (_disposed || bytes == null || bytes.isEmpty) continue;
          _onlineFrames[target] = bytes;
          if (_onlineFrames.length > _cacheLimit) {
            _onlineFrames.remove(_onlineFrames.keys.first);
          }
          final latest = _latestOnlineTarget;
          if (latest != null) _showNearest(latest);
        }
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _localFrame(Duration target) async {
    try {
      final bytes = await _localCh.invokeMethod<Uint8List>('frame', {
        'url': uri,
        'positionMs': target.inMilliseconds,
        'headers': headers,
        'maxWidth': 320,
      });
      if (!_disposed && bytes != null && bytes.isNotEmpty) frame.value = bytes;
    } catch (e) {
      debugPrint('[seekpreview] local ERROR: $e');
    }
  }

  Future<Uint8List?> _nativeFrame(Duration target) async {
    try {
      return await _nativeCh.invokeMethod<Uint8List>('frame', {
        'url': uri,
        'positionMs': target.inMilliseconds,
        'headers': headers,
      });
    } catch (e) {
      debugPrint('[seekpreview] native ERROR: $e');
      return null;
    }
  }

  Future<void> release() async => dispose();

  Future<void> dispose() async {
    _disposed = true;
    _prefetch?.cancel();
    _giveUpTimer?.cancel();
    _pending = null;
    _warmTargets.clear();
    _onlineFrames.clear();
    try {
      await (local ? _localCh : _nativeCh).invokeMethod('release');
    } catch (_) {}
  }
}
