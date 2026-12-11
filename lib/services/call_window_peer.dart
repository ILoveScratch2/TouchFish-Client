import 'dart:async';

import 'package:flutter/widgets.dart';

import '../utils/talker.dart';
import 'real_rtc_peer.dart';
import 'rtc_peer.dart';

/// 通话窗口引擎里的"媒体端"。
///
/// 主引擎把 P2P 操作（`init` / `offer` / `answer` / ...）转成一条条
/// `toWindow` 消息发过来，这里把它们翻译成本引擎内的 [RtcPeer] 调用；
/// 反过来 PeerConnection 的事件（ICE candidate / 连接状态 / 远端轨道）
/// 通过 [onEvent] 回传给主引擎。
///
/// 这样 PeerConnection、摄像头采集、纹理渲染全都留在窗口自己的引擎里，
/// 主引擎不需要（也没办法）共享纹理。
class CallWindowPeer {
  CallWindowPeer({
    required this.onEvent,
    RtcPeerFactory factory = RealRtcPeer.create,
  }) : _factory = factory;

  /// 回传 PeerConnection 事件：`ice` / `iceState` / `remoteTrack`。
  final void Function(String event, Map<String, Object?> payload) onEvent;

  final RtcPeerFactory _factory;

  /// 本地 PeerConnection 换了（新建 / 释放）——窗口要重建视频控件。
  void Function()? onPeerChanged;

  RtcPeer? _peer;
  final List<StreamSubscription<Object?>> _subscriptions = [];

  RtcPeer? get peer => _peer;

  bool get hasPeer => _peer != null;

  Widget? get localVideo => _peer?.localVideo;

  Widget? get remoteVideo => _peer?.remoteVideo;

  /// 处理主引擎转发来的一条指令；返回值会原样回给主引擎。
  Future<Object?> handle(String method, Map<String, dynamic> arguments) async {
    switch (method) {
      case 'init':
        await _disposePeer();
        final peer = await _factory(
          videoEnabled: arguments['videoEnabled'] as bool? ?? true,
          iceServers: _iceServers(arguments['iceServers']),
        );
        _peer = peer;
        _listen(peer);
        onPeerChanged?.call();
        return null;
      case 'offer':
        return _requirePeer().createOffer();
      case 'answer':
        return _requirePeer().createAnswer();
      case 'setRemoteDescription':
        await _requirePeer().setRemoteDescription(_map(arguments['sdp']));
        return null;
      case 'addCandidate':
        await _requirePeer().addCandidate(_map(arguments['candidate']));
        return null;
      case 'mic':
        await _requirePeer().setMicEnabled(arguments['enabled'] as bool? ?? true);
        return null;
      case 'camera':
        await _requirePeer().setCameraEnabled(
          arguments['enabled'] as bool? ?? true,
        );
        return null;
      case 'cameras':
        return [
          for (final camera in await _requirePeer().listCameras())
            {'id': camera.id, 'label': camera.label},
        ];
      case 'switchCamera':
        final deviceId = arguments['deviceId'];
        if (deviceId is String) await _requirePeer().switchCamera(deviceId);
        return null;
      case 'dispose':
        await _disposePeer();
        return null;
      default:
        talker.warning('Unknown call window peer method: $method');
        return null;
    }
  }

  Future<List<RtcCameraDevice>> listCameras() async =>
      await _peer?.listCameras() ?? const [];

  Future<void> switchCamera(String deviceId) async {
    await _requirePeer().switchCamera(deviceId);
  }

  Future<void> dispose() => _disposePeer();

  RtcPeer _requirePeer() {
    final peer = _peer;
    if (peer == null) {
      throw StateError('The call window has no active peer connection yet');
    }
    return peer;
  }

  void _listen(RtcPeer peer) {
    _subscriptions
      ..add(
        peer.onIceCandidate.listen(
          (candidate) => onEvent('ice', {'candidate': candidate}),
        ),
      )
      ..add(
        peer.onIceConnectionState.listen(
          (state) => onEvent('iceState', {'state': state}),
        ),
      )
      ..add(peer.onRemoteTrack.listen((_) => onEvent('remoteTrack', const {})));
  }

  Future<void> _disposePeer() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    final peer = _peer;
    _peer = null;
    if (peer == null) return;
    try {
      await peer.dispose();
    } catch (error, stackTrace) {
      talker.error('Failed to dispose the call window peer', error, stackTrace);
    }
    onPeerChanged?.call();
  }

  List<Map<String, dynamic>>? _iceServers(Object? raw) {
    if (raw is! List) return null;
    return [
      for (final entry in raw)
        if (entry is Map) entry.cast<String, dynamic>(),
    ];
  }

  Map<String, dynamic> _map(Object? raw) {
    if (raw is! Map) throw ArgumentError('Expected a map, got $raw');
    return raw.cast<String, dynamic>();
  }
}
