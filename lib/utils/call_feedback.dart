import 'dart:async';

import '../services/rtc_peer.dart';
import 'haptics.dart';

/// 触感强度
enum CallRingIntensity { light, medium, heavy }

/// 接通前的触感反馈
class CallRingFeedback {
  CallRingFeedback({
    this.onPulse,
    this.enabled,
    this.incomingInterval = const Duration(milliseconds: 1800),
    this.outgoingInterval = const Duration(seconds: 3),
    this.doublePulseGap = const Duration(milliseconds: 180),
  });

  /// 测试注入
  final void Function(CallRingIntensity intensity)? onPulse;

  /// 测试注入
  final bool Function()? enabled;

  final Duration incomingInterval;
  final Duration outgoingInterval;

  final Duration doublePulseGap;

  Timer? _loop;
  Timer? _echo;
  RtcCallState _state = RtcCallState.idle;

  /// 跟随通话状态启停
  void sync(RtcCallState state) {
    if (state == _state) return;
    _state = state;
    _stopTimers();
    if (!_active) return;
    switch (state) {
      case RtcCallState.incoming:
        _loop = Timer.periodic(incomingInterval, (_) => _doublePulse());
        // 不等第一个周期
        _doublePulse();
        break;
      case RtcCallState.outgoing:
        _loop = Timer.periodic(
          outgoingInterval,
          (_) => _emit(CallRingIntensity.light),
        );
        _emit(CallRingIntensity.light);
        break;
      default:
        break;
    }
  }

  /// 立即静音（不改变状态机）。
  void stop() {
    _state = RtcCallState.idle;
    _stopTimers();
  }

  void _doublePulse() {
    _emit(CallRingIntensity.heavy);
    _echo?.cancel();
    _echo = Timer(doublePulseGap, () => _emit(CallRingIntensity.medium));
  }

  void _stopTimers() {
    _loop?.cancel();
    _loop = null;
    _echo?.cancel();
    _echo = null;
  }

  bool get _active {
    if (!Haptics.supported) return false;
    final override = enabled;
    return override != null ? override() : Haptics.enabled;
  }

  void _emit(CallRingIntensity intensity) {
    final pulse = onPulse;
    if (pulse != null) {
      pulse(intensity);
      return;
    }
    switch (intensity) {
      case CallRingIntensity.light:
        Haptics.light();
        break;
      case CallRingIntensity.medium:
        Haptics.medium();
        break;
      case CallRingIntensity.heavy:
        Haptics.heavy();
        break;
    }
  }
}
