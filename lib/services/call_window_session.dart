import 'dart:async';

import 'package:flutter/services.dart';

import '../utils/talker.dart';
import 'call_window_channel.dart';

/// 主引擎侧与通话窗口（第二个 Flutter 引擎）的一条通信会话。
///
/// 协议很小，就两种消息：
/// * `toWindow`：主引擎 → 通话窗口（`update` 推状态、`peer` 转发 P2P 操作）
/// * `toHost`：通话窗口 → 主引擎（`ready`、用户操作、PeerConnection 事件）
class CallWindowSession {
  CallWindowSession(this._channel);

  final CallWindowChannel _channel;

  /// 通话窗口发来的操作：`accept` / `decline` / `hangup` / `toggleMute` /
  /// `toggleCamera` / `retry` / `listCameras` / `switchCamera` / `close`。
  ///
  /// 返回值会原样回给通话窗口（相机列表之类的请求才有意义）。
  Future<Object?> Function(String action, Map<String, dynamic> arguments)?
  onAction;

  /// 通话窗口就绪（此后 `toWindow` 才能送达）。
  void Function()? onReady;

  /// 通话窗口被关掉（子引擎随后销毁）。
  void Function()? onClosed;

  final Completer<void> _ready = Completer<void>();
  final StreamController<Map<String, dynamic>> _iceCandidates =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<String> _iceStates =
      StreamController<String>.broadcast();
  final StreamController<void> _remoteTracks =
      StreamController<void>.broadcast();

  bool _disposed = false;

  bool get isReady => _ready.isCompleted;

  bool get isClosed => _disposed;

  /// 通话窗口里那个 PeerConnection 的事件（窗口引擎才是真正的媒体端）。
  Stream<Map<String, dynamic>> get onIceCandidate => _iceCandidates.stream;

  Stream<String> get onIceConnectionState => _iceStates.stream;

  Stream<void> get onRemoteTrack => _remoteTracks.stream;

  Future<void> attach() => _channel.setMethodCallHandler(_onMessage);

  Future<void> waitReady({Duration timeout = const Duration(seconds: 20)}) =>
      _ready.future.timeout(timeout);

  /// 推一份通话状态给通话窗口（失败无所谓，窗口可能正在关闭）。
  Future<void> pushSnapshot(Map<String, dynamic> snapshot) async {
    if (_disposed) return;
    try {
      await _channel.invoke<Object?>('toWindow', {
        'm': 'update',
        'a': snapshot,
      });
    } catch (error) {
      talker.debug('Failed to push call window snapshot: $error');
    }
  }

  /// 在通话窗口引擎里执行一次 P2P 操作（`init` / `offer` / `answer` / ...）。
  Future<Object?> peerCall(String method, [Map<String, dynamic>? arguments]) {
    if (_disposed) {
      throw StateError('Call window session is closed');
    }
    return _channel.invoke<Object?>('toWindow', {
      'm': 'peer',
      'a': {'method': method, 'args': ?arguments},
    });
  }

  /// 提醒通话窗口重新报到一次。
  ///
  /// 复用已经开着的窗口时才会用到：那个窗口的 `ready` 早在主引擎挂上监听之前
  /// 就打空了，光靠窗口自己重试补不回来。
  Future<void> requestReady() async {
    if (_disposed) return;
    try {
      await _channel.invoke<Object?>('toWindow', {'m': 'hello'});
    } catch (error) {
      talker.debug('Failed to nudge the call window for ready: $error');
    }
  }

  Future<Object?> _onMessage(MethodCall call) async {
    if (call.method != 'toHost') return null;
    final arguments = call.arguments;
    if (arguments is! Map) return null;
    final method = arguments['m'];
    if (method is! String) return null;
    final rawPayload = arguments['a'];
    final payload = rawPayload is Map
        ? rawPayload.cast<String, dynamic>()
        : const <String, dynamic>{};

    switch (method) {
      case 'ready':
        if (!_ready.isCompleted) {
          _ready.complete();
          onReady?.call();
        }
        return null;
      case 'peerEvent':
        _handlePeerEvent(payload);
        return null;
      case 'close':
        onClosed?.call();
        return null;
      default:
        final handler = onAction;
        if (handler == null) {
          talker.warning('Call window action "$method" has no handler');
          return null;
        }
        return handler(method, payload);
    }
  }

  void _handlePeerEvent(Map<String, dynamic> payload) {
    if (_disposed) return;
    final event = payload['event'];
    switch (event) {
      case 'ice':
        final candidate = payload['candidate'];
        if (candidate is Map) {
          _iceCandidates.add(candidate.cast<String, dynamic>());
        }
        break;
      case 'iceState':
        final state = payload['state'];
        if (state is String) _iceStates.add(state);
        break;
      case 'remoteTrack':
        _remoteTracks.add(null);
        break;
    }
  }

  /// 通知通话窗口：它自己的 PeerConnection 已经没用了。
  Future<void> releasePeer() async {
    if (_disposed) return;
    try {
      await _channel.invoke<Object?>('toWindow', {
        'm': 'peer',
        'a': {'method': 'dispose'},
      });
    } catch (error) {
      talker.debug('Failed to release call window peer: $error');
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    try {
      await _channel.setMethodCallHandler(null);
    } catch (error) {
      talker.debug('Failed to detach call window channel: $error');
    }
    unawaited(_iceCandidates.close());
    unawaited(_iceStates.close());
    unawaited(_remoteTracks.close());
  }
}
