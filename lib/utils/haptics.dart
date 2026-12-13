import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';

/// 触觉反馈统一入口
abstract final class Haptics {
  const Haptics._();

  static bool enabled = true;

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static bool get _supported => supported;

  static void selection() {
    if (!enabled || !_supported) return;
    _fire(HapticFeedback.selectionClick);
  }

  static void light() {
    if (!enabled || !_supported) return;
    _fire(HapticFeedback.lightImpact);
  }

  static void medium() {
    if (!enabled || !_supported) return;
    _fire(HapticFeedback.mediumImpact);
  }

  static void heavy() {
    if (!enabled || !_supported) return;
    _fire(HapticFeedback.heavyImpact);
  }

  static void _fire(Future<void> Function() task) {
    try {
      task().catchError((Object _) {});
    } catch (_) {
      // 没有 binding / 实现
    }
  }
}
