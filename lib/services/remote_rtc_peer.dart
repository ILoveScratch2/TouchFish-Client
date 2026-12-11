import 'dart:async';

import 'package:flutter/widgets.dart';

import '../utils/talker.dart';
import 'call_window_service.dart';
import 'call_window_session.dart';
import 'real_rtc_peer.dart';
import 'rtc_peer.dart';

/// 媒体跑在**独立通话窗口**里的 [RtcPeer]。
///
/// 真正的 PeerConnection / 采集 / 渲染都在第二个 Flutter 引擎里（那个窗口的
/// 插件实例、纹理、渲染器都属于它自己），主引擎这边只做信令转发：
/// SDP、ICE、麦克风开关全部过 [CallWindowSession]，画面由窗口自己绘制。
class RemoteRtcPeer implements RtcPeer {
  RemoteRtcPeer._(this._session) {
    _subscriptions = <StreamSubscription<Object?>>[
      _session.onIceCandidate.listen(_candidates.add),
      _session.onIceConnectionState.listen(_states.add),
      _session.onRemoteTrack.listen(_tracks.add),
    ];
  }

  final CallWindowSession _session;
  late final List<StreamSubscription<Object?>> _subscriptions;

  final StreamController<Map<String, dynamic>> _candidates =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<String> _states = StreamController<String>.broadcast();
  final StreamController<void> _tracks = StreamController<void>.broadcast();

  bool _disposed = false;

  /// 创建远端对端：先确保通话窗口可用，再让窗口引擎采集本地媒体。
  ///
  /// 窗口开不出来时退回主引擎里的 [RealRtcPeer]（主窗口的通话页兜底显示），
  /// 否则用户会既看不到窗口也看到不画面。
  static Future<RtcPeer> create({
    required bool videoEnabled,
    List<Map<String, dynamic>>? iceServers,
  }) async {
    CallWindowSession session;
    try {
      session = await CallWindowService.instance.sessionForCall();
    } catch (error, stackTrace) {
      talker.error(
        'Call window unavailable; falling back to in-app media',
        error,
        stackTrace,
      );
      return RealRtcPeer.create(
        videoEnabled: videoEnabled,
        iceServers: iceServers,
      );
    }
    await session.peerCall('init', {
      'videoEnabled': videoEnabled,
      'iceServers': ?iceServers,
    });
    return RemoteRtcPeer._(session);
  }

  /// 画面都在通话窗口里，主引擎没有可用的渲染器。
  @override
  Widget? get localVideo => null;

  @override
  Widget? get remoteVideo => null;

  @override
  Stream<Map<String, dynamic>> get onIceCandidate => _candidates.stream;

  @override
  Stream<String> get onIceConnectionState => _states.stream;

  @override
  Stream<void> get onRemoteTrack => _tracks.stream;

  @override
  Future<Map<String, dynamic>> createOffer() async {
    final result = await _session.peerCall('offer');
    return _asSdp(result, 'offer');
  }

  @override
  Future<Map<String, dynamic>> createAnswer() async {
    final result = await _session.peerCall('answer');
    return _asSdp(result, 'answer');
  }

  Map<String, dynamic> _asSdp(Object? result, String type) {
    if (result is! Map || result['sdp'] is! String) {
      throw StateError('Call window returned an invalid $type description');
    }
    return result.cast<String, dynamic>();
  }

  @override
  Future<void> setRemoteDescription(Map<String, dynamic> sdp) async {
    await _session.peerCall('setRemoteDescription', {'sdp': sdp});
  }

  @override
  Future<void> addCandidate(Map<String, dynamic> candidate) async {
    await _session.peerCall('addCandidate', {'candidate': candidate});
  }

  @override
  Future<void> setMicEnabled(bool enabled) async {
    await _session.peerCall('mic', {'enabled': enabled});
  }

  @override
  Future<void> setCameraEnabled(bool enabled) async {
    await _session.peerCall('camera', {'enabled': enabled});
  }

  @override
  Future<List<RtcCameraDevice>> listCameras() async {
    final result = await _session.peerCall('cameras');
    if (result is! List) return const [];
    return [
      for (final entry in result)
        if (entry is Map)
          RtcCameraDevice(
            id: entry['id'] as String? ?? '',
            label: entry['label'] as String? ?? '',
          ),
    ];
  }

  @override
  Future<void> switchCamera(String deviceId) async {
    await _session.peerCall('switchCamera', {'deviceId': deviceId});
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _session.releasePeer();
    await _candidates.close();
    await _states.close();
    await _tracks.close();
  }
}
