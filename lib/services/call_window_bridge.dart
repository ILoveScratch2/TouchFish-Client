import 'dart:async';

import 'package:flutter/services.dart';

import '../utils/talker.dart';
import 'call_window_channel.dart';
import 'call_window_peer.dart';
import 'real_rtc_peer.dart';
import 'rtc_peer.dart';

/// 通话窗口（第二个引擎）这一侧的接线板。
///
/// 主引擎发来的 `toWindow` 消息在这里落成 [snapshot] 和 [CallWindowPeer] 调用；
/// 窗口自己的按钮与 PeerConnection 事件再通过 `toHost` 发回去。
///
/// 抽成独立类（而不是塞进界面）是为了让整套双端协议能在单元测试里跑完，
/// 不需要真的开第二个 Flutter 引擎——那儿只有人肉点得出来。
class CallWindowBridge {
  CallWindowBridge({
    required CallWindowChannel channel,
    RtcPeerFactory peerFactory = RealRtcPeer.create,
    this.readyRetryInterval = const Duration(milliseconds: 200),
    this.readyAttempts = 50,
  }) : _channel = channel,
       _peerFactory = peerFactory;

  final CallWindowChannel _channel;
  final RtcPeerFactory _peerFactory;

  /// `ready` 重试间隔 / 次数（测试时调小）。
  final Duration readyRetryInterval;
  final int readyAttempts;

  late final CallWindowPeer _peer = CallWindowPeer(
    onEvent: _forwardPeerEvent,
    factory: _peerFactory,
  )..onPeerChanged = () => onPeerChanged?.call();

  /// 主引擎推过来的最新一份通话状态。
  Map<String, dynamic> snapshot = const {};

  /// 快照变了 / 本地 PeerConnection 换了：界面要重建。
  void Function()? onSnapshotChanged;
  void Function()? onPeerChanged;

  bool _disposed = false;

  CallWindowPeer get peer => _peer;

  bool get isDisposed => _disposed;

  Future<void> attach() => _channel.setMethodCallHandler(handleMessage);

  /// 处理一条 `toWindow` 消息：`update` 推状态、`peer` 转发 P2P 操作。
  Future<Object?> handleMessage(MethodCall call) async {
    if (call.method != 'toWindow') return null;
    final arguments = call.arguments;
    if (arguments is! Map) return null;
    final method = arguments['m'];
    if (method is! String) return null;
    final rawPayload = arguments['a'];
    final payload = rawPayload is Map
        ? rawPayload.cast<String, dynamic>()
        : const <String, dynamic>{};

    switch (method) {
      case 'update':
        if (_disposed) return null;
        snapshot = payload;
        onSnapshotChanged?.call();
        return null;
      case 'hello':
        // 主引擎复用一个已经开着的窗口时会补一句 hello：窗口启动时的 ready
        // 可能早就打空过了（那时主引擎还没挂上监听），重发一次也无害。
        unawaited(announceReady());
        return null;
      case 'peer':
        final peerMethod = payload['method'];
        if (peerMethod is! String) return null;
        final rawArguments = payload['args'];
        return _peer.handle(
          peerMethod,
          rawArguments is Map
              ? rawArguments.cast<String, dynamic>()
              : const <String, dynamic>{},
        );
      default:
        talker.warning('Unknown toWindow method: $method');
        return null;
    }
  }

  /// 告诉主引擎"窗口起来了"，失败就重试。
  ///
  /// 主引擎先 `WindowController.create` 拿到窗口、再挂通道处理函数，所以头几次
  /// `ready` 可能撞上"对端还没注册"；`ready` 本身是幂等的，重发无害。
  Future<bool> announceReady() async {
    for (var attempt = 0; attempt < readyAttempts && !_disposed; attempt++) {
      try {
        await _send('ready');
        return true;
      } catch (error) {
        talker.debug(
          'Call window host is not listening yet (attempt ${attempt + 1}): '
          '$error',
        );
      }
      await Future<void>.delayed(readyRetryInterval);
    }
    return false;
  }

  /// 用户在窗口里点了什么（`accept` / `decline` / `hangup` / ...）。
  Future<Object?> sendAction(
    String action, [
    Map<String, dynamic>? arguments,
  ]) => _send(action, arguments);

  /// 通知主引擎窗口要关了，顺手把本地媒体放掉。
  Future<void> notifyClosed() async {
    try {
      await _send('close');
    } catch (error) {
      // 主引擎可能已经先没了，窗口还是要关
      talker.debug('Failed to notify the host about closing: $error');
    }
    await _peer.dispose();
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _peer.dispose();
    try {
      await _channel.setMethodCallHandler(null);
    } catch (error) {
      talker.debug('Failed to detach the call window channel: $error');
    }
  }

  Future<Object?> _send(String method, [Map<String, dynamic>? payload]) async {
    if (_disposed) return null;
    final message = <String, dynamic>{'m': method};
    if (payload != null) message['a'] = payload;
    return _channel.invoke<Object?>('toHost', message);
  }

  void _forwardPeerEvent(String event, Map<String, Object?> payload) {
    unawaited(
      _send('peerEvent', {'event': event, ...payload}).catchError((
        Object error,
      ) {
        talker.debug('Failed to forward a call window peer event: $error');
        return null;
      }),
    );
  }
}
