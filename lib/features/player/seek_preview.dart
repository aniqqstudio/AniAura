import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Generates Netflix/CloudStream-style scrub-preview frames.
class SeekPreview {
  final String uri;
  final Map<String, String>? headers;
  final bool local;

  static const MethodChannel _ch = MethodChannel('AniAura/seek_preview');

  final ValueNotifier<Uint8List?> frame = ValueNotifier<Uint8List?>(null);
  final ValueNotifier<bool> timedOut = ValueNotifier<bool>(false);
  Timer? _giveUpTimer;
  static const _giveUpDelay = Duration(seconds: 5);

  SeekPreview({required this.uri, this.headers, required this.local});

  Duration? _target;
  bool _busy = false;
  bool _released = false;

  void request(Duration at) {
    if (_released) return;
    _target = at;
    _giveUpTimer?.cancel();
    timedOut.value = false;
    _giveUpTimer = Timer(_giveUpDelay, () {
      if (!_released) timedOut.value = true;
    });
    _kick();
  }

  Future<void> _kick() async {
    if (_busy || _released) return;
    final target = _target;
    if (target == null) return;
    _busy = true;
    try {
      final bytes = await _ch.invokeMethod<Uint8List>('frame', {
        'uri': uri,
        'headers': headers,
        'positionMs': target.inMilliseconds,
        'local': local,
      });
      if (!_released && bytes != null && _target == target) {
        frame.value = bytes;
        timedOut.value = false;
        _giveUpTimer?.cancel();
      }
    } catch (e) {
      debugPrint('SeekPreview frame failed: $e');
    } finally {
      _busy = false;
      if (!_released && _target != null && _target != target) {
        unawaited(_kick());
      }
    }
  }

  Future<void> release() async {
    _released = true;
    _giveUpTimer?.cancel();
    try {
      await _ch.invokeMethod('release');
    } catch (_) {}
  }
}
