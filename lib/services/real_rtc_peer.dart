import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
import 'package:flutter/widgets.dart';

import 'rtc_peer.dart';
import '../utils/talker.dart';

/// 依据枚举出的设备与用户是否要视频
/// 决定请求媒体
@visibleForTesting
({bool audio, bool video}) resolveMediaAvailability(
  Iterable<String> deviceKinds, {
  required bool videoRequested,
}) {
  final hasMic = deviceKinds.contains('audioinput');
  final hasCamera = deviceKinds.contains('videoinput');
  return (audio: hasMic, video: videoRequested && hasCamera);
}

/// 构建 camera
@visibleForTesting
dynamic buildVideoConstraints(String? deviceId, {required bool isWeb}) {
  if (deviceId == null || deviceId.isEmpty) return true;
  if (isWeb) {
    return {
      'deviceId': {'exact': deviceId},
    };
  }
  return {
    'optional': [
      {'sourceId': deviceId},
    ],
  };
}

/// 基于 flutter_webrtc 的真实通话会话。
class RealRtcPeer implements RtcPeer {
  final rtc.RTCPeerConnection _pc;
  final rtc.MediaStream _localStream;
  rtc.MediaStream? _remoteStream;
  final rtc.RTCVideoRenderer _localRenderer = rtc.RTCVideoRenderer();
  final rtc.RTCVideoRenderer _remoteRenderer = rtc.RTCVideoRenderer();
  /// 当前是否真的有视频轨
  bool _hasVideo;

  /// 本次通话是否请求过视频
  final bool _videoRequested;
  final dynamic _navigator;
  bool _disposed = false;
  rtc.RTCRtpSender? _videoSender;
  Future<void>? _videoSenderReady;
  rtc.MediaStreamTrack? _videoTrack;
  final List<rtc.MediaStream> _replacementStreams = [];

  /// 远端画面是否真的出过一帧
  bool _remoteHasFrame = false;

  final _candidateController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _stateController = StreamController<String>.broadcast();
  final _remoteTrackController = StreamController<void>.broadcast();

  RealRtcPeer._(
    this._pc,
    this._localStream,
    this._hasVideo,
    this._navigator,
    this._videoRequested,
  ) {
    _pc.onIceCandidate = (candidate) {
      final value = candidate.candidate;
      if (value == null || value.isEmpty) return;
      _candidateController.add(candidate.toMap());
    };
    _pc.onIceConnectionState = (state) {
      final normalized = state.toString().split('.').last.toLowerCase();
      final value = normalized.endsWith('completed')
          ? 'completed'
          : normalized.endsWith('connected')
          ? 'connected'
          : normalized.endsWith('failed')
          ? 'failed'
          : normalized.endsWith('disconnected')
          ? 'disconnected'
          : normalized;
      if (value == 'connected' || value == 'completed' || value == 'failed') {
        talker.info(
          'RTC state=$value: local video=${_localStream.getVideoTracks().length} '
          'audio=${_localStream.getAudioTracks().length}, '
          'remote video=${_remoteStream?.getVideoTracks().length ?? 0} '
          'audio=${_remoteStream?.getAudioTracks().length ?? 0}',
        );
      }
      _stateController.add(value);
    };
    _remoteRenderer.addListener(_onRemoteRendererValue);
    _pc.onTrack = (event) async {
      if (_disposed) return;
      final stream = event.streams.isNotEmpty
          ? event.streams.first
          : (_remoteStream ??= await rtc.createLocalMediaStream('remote'));
      if (event.streams.isEmpty) {
        await stream.addTrack(event.track);
      }
      if (!identical(_remoteStream, stream)) {
        // 远端流重置
        _remoteHasFrame = false;
      }
      _remoteStream = stream;
      _remoteRenderer.srcObject = stream;
      if (!_remoteTrackController.isClosed) {
        _remoteTrackController.add(null);
      }
    };
    final audioTracks = _localStream.getAudioTracks();
    final videoTracks = _localStream.getVideoTracks();
    final track = videoTracks.isEmpty ? null : videoTracks.first;
    _videoSenderReady = () async {
      await Future.wait(
        audioTracks.map((audioTrack) => _pc.addTrack(audioTrack, _localStream)),
      );
      if (track != null && _hasVideo) {
        _videoTrack = track;
        _videoSender = await _pc.addTrack(track, _localStream);
      }
    }();
  }

  void _onRemoteRendererValue() {
    if (_disposed || _remoteHasFrame) return;
    if (_remoteRenderer.value.width <= 0) return;
    _remoteHasFrame = true;
    // 远端首帧到达时界面重建
    if (!_remoteTrackController.isClosed) {
      _remoteTrackController.add(null);
    }
  }

  /// 创建会话
  static Future<RealRtcPeer> create({
    required bool videoEnabled,
    List<Map<String, dynamic>>? iceServers,
    rtc.RTCFactory? factory,
  }) async {
    final servers =
        iceServers ??
        const [
          {
            'urls': ['stun:stun.epygi.com', 'stun:stun.fitauto.ru'],
          },
        ];
    final navigator = factory?.navigator ?? rtc.navigator;

    // 探测真实可用的输入设备
    // 微软屎山 Windows 原生 GetUserAudio 在 audio:true 且 RecordingDevices() 为 0 时会越界读索引 0
    var audioAvailable = true;
    var videoAvailable = false;
    try {
      final devices = await navigator.mediaDevices.enumerateDevices();
      final availability = resolveMediaAvailability(
        devices.map((d) => d.kind ?? ''),
        videoRequested: videoEnabled,
      );
      audioAvailable = availability.audio;
    } catch (_) {
      // 枚举失败属异常情况：退回全请求，与旧行为一致。
    }

    rtc.MediaStream stream;
    if (videoEnabled) {
      try {
        stream = await navigator.mediaDevices.getUserMedia({
          'audio': audioAvailable,
          'video': buildVideoConstraints(null, isWeb: kIsWeb),
        });
      } catch (error, stackTrace) {
        talker.warning('Video capture failed; falling back to audio', error);
        talker.error('Video capture details', error, stackTrace);
        try {
          stream = await navigator.mediaDevices.getUserMedia({
            'audio': audioAvailable,
            'video': buildVideoConstraints(null, isWeb: kIsWeb),
          });
        } catch (retryError, retryStackTrace) {
          talker.error(
            'Generic video capture retry failed; using audio only',
            retryError,
            retryStackTrace,
          );
          stream = await navigator.mediaDevices.getUserMedia({
            'audio': audioAvailable,
            'video': false,
          });
        }
      }
    } else {
      stream = await navigator.mediaDevices.getUserMedia({
        'audio': audioAvailable,
        'video': false,
      });
    }
    videoAvailable = videoEnabled && stream.getVideoTracks().isNotEmpty;
    if (videoEnabled && !videoAvailable) {
      talker.warning(
        'Video capture returned no video tracks; continuing with audio only',
      );
    }
    final pc = await (factory == null
        ? rtc.createPeerConnection({'iceServers': servers})
        : factory.createPeerConnection({'iceServers': servers}));
    // 排查
    talker.info(
      'RTC local media: video=${stream.getVideoTracks().length} '
      'audio=${stream.getAudioTracks().length} videoAvailable=$videoAvailable',
    );
    final peer = RealRtcPeer._(
      pc,
      stream,
      videoAvailable,
      navigator,
      videoEnabled,
    );
    await peer._localRenderer.initialize();
    peer._localRenderer.srcObject = stream;
    await peer._remoteRenderer.initialize();
    await peer._videoSenderReady;
    return peer;
  }

  @override
  Widget? get localVideo => _hasVideo ? RtcVideoPreview(_localRenderer) : null;

  @override
  Widget? get remoteVideo {
    final stream = _remoteStream;
    if (stream == null || stream.getVideoTracks().isEmpty) return null;
    if (!_remoteHasFrame) return null;
    return RtcVideoPreview(_remoteRenderer);
  }

  @override
  Stream<Map<String, dynamic>> get onIceCandidate =>
      _candidateController.stream;

  @override
  Stream<String> get onIceConnectionState => _stateController.stream;

  @override
  Stream<void> get onRemoteTrack => _remoteTrackController.stream;
  Future<void> _reserveVideoMline() async {
    if (_videoSender != null || !_videoRequested || _disposed) return;
    try {
      final transceiver = await _pc.addTransceiver(
        kind: rtc.RTCRtpMediaType.RTCRtpMediaTypeVideo,
        init: rtc.RTCRtpTransceiverInit(
          direction: rtc.TransceiverDirection.SendRecv,
        ),
      );
      _videoSender = transceiver.sender;
      talker.info('Reserved an empty video m-line for a late camera switch');
    } catch (error, stackTrace) {
      talker.error('Failed to reserve a video m-line', error, stackTrace);
    }
  }

  @override
  Future<Map<String, dynamic>> createOffer() async {
    await _videoSenderReady;
    await _reserveVideoMline();
    final desc = await _pc.createOffer();
    await _pc.setLocalDescription(desc);
    await _logTransceiverDirections('offer');
    return {'sdp': desc.sdp, 'sdp_type': desc.type};
  }

  @override
  Future<Map<String, dynamic>> createAnswer() async {
    await _videoSenderReady;
    final desc = await _pc.createAnswer();
    await _pc.setLocalDescription(desc);
    await _logTransceiverDirections('answer');
    return {'sdp': desc.sdp, 'sdp_type': desc.type};
  }

  Future<void> _logTransceiverDirections(String phase) async {
    try {
      final transceivers = await _pc.getTransceivers();
      final parts = <String>[];
      for (final t in transceivers) {
        final direction = await t.getDirection();
        parts.add(
          '${t.mid.isEmpty ? '-' : t.mid}:${t.sender.track?.kind ?? '?'}=${direction.name}',
        );
      }
      talker.debug('transceivers after $phase: ${parts.join(', ')}');
    } catch (_) {
    }
  }

  @override
  Future<void> setRemoteDescription(Map<String, dynamic> sdp) async {
    await _pc.setRemoteDescription(
      rtc.RTCSessionDescription(
        sdp['sdp'] as String?,
        sdp['sdp_type'] as String?,
      ),
    );
  }

  @override
  Future<void> addCandidate(Map<String, dynamic> candidate) async {
    await _pc.addCandidate(
      rtc.RTCIceCandidate(
        candidate['candidate'] as String?,
        candidate['sdpMid'] as String?,
        candidate['sdpMLineIndex'] as int?,
      ),
    );
  }

  @override
  Future<void> setMicEnabled(bool enabled) async {
    for (final track in _localStream.getAudioTracks()) {
      track.enabled = enabled;
    }
  }

  @override
  Future<void> setCameraEnabled(bool enabled) async {
    final track = _videoTrack;
    if (track == null) return;
    track.enabled = enabled;
  }

  @override
  Future<List<RtcCameraDevice>> listCameras() async {
    final rawDevices = await _navigator.mediaDevices.enumerateDevices();
    final cameras = <RtcCameraDevice>[];
    for (final rawDevice in rawDevices) {
      final device = rawDevice as rtc.MediaDeviceInfo;
      final deviceId = device.deviceId;
      if (device.kind != 'videoinput' || deviceId.isEmpty) {
        continue;
      }
      cameras.add(RtcCameraDevice(id: deviceId, label: device.label));
    }
    return cameras;
  }

  @override
  Future<void> switchCamera(String deviceId) async {
    await _videoSenderReady;
    final sender = _videoSender;
    if (sender == null) {
      throw StateError('This call has no video channel to switch');
    }

    rtc.MediaStream stream;
    try {
      stream = await _navigator.mediaDevices.getUserMedia({
        'audio': false,
        'video': buildVideoConstraints(deviceId, isWeb: kIsWeb),
      });
    } catch (error, stackTrace) {
      talker.error('Opening camera "$deviceId" failed', error, stackTrace);
      rethrow;
    }

    final nextTracks = stream.getVideoTracks();
    final nextTrack = nextTracks.isEmpty ? null : nextTracks.first;
    if (nextTrack == null) {
      await _disposeStream(stream);
      throw StateError('Camera "$deviceId" has no video track');
    }

    final actualId = (nextTrack.getSettings()['deviceId'] as String?) ?? '';
    if (deviceId.isNotEmpty && actualId.isNotEmpty && actualId != deviceId) {
      talker.warning(
        'Camera switch fell back to "$actualId" (wanted "$deviceId"); '
        'keeping the current camera',
      );
      await _disposeStream(stream);
      throw StateError(
        'Camera "$deviceId" is unavailable '
        '(the system fell back to "$actualId")',
      );
    }

    final previous = _videoTrack;
    try {
      await sender.replaceTrack(nextTrack);
      if (previous != null) {
        try {
          await _localStream.removeTrack(previous);
        } catch (error) {
          talker.debug('Failed to drop the old video track: $error');
        }
      }
      await _localStream.addTrack(nextTrack);
      _replacementStreams.add(stream);
      _videoTrack = nextTrack;
      _hasVideo = true;

      // 换了轨道不等于换了画面
      if (!await _bindAndAwaitFirstFrame(nextTrack)) {
        throw StateError('Camera "$deviceId" produced no frames');
      }
    } catch (error, stackTrace) {
      talker.error(
        'Camera switch to "$deviceId" failed; rolling back to the previous one',
        error,
        stackTrace,
      );
      await _restoreVideoTrack(sender, previous);
      await _disposeStream(stream);
      rethrow;
    }

    if (previous != null) {
      try {
        await previous.stop();
      } catch (_) {}
    }
    talker.info(
      'Camera switched: requested="$deviceId" '
      'actual="${actualId.isEmpty ? deviceId : actualId}"',
    );
  }

  /// 本地预览绑定
  Future<void> _bindLocalRenderer(rtc.MediaStreamTrack? track) async {
    try {
      await _localRenderer.setSrcObject();
      await _localRenderer.setSrcObject(
        stream: track == null ? null : _localStream,
        trackId: track?.id,
      );
    } catch (error, stackTrace) {
      talker.error('Failed to bind the local preview', error, stackTrace);
    }
  }

  /// 绑定新轨道并等首帧
  Future<bool> _bindAndAwaitFirstFrame(rtc.MediaStreamTrack track) async {
    final firstFrame = Completer<void>();
    final previousCallback = _localRenderer.onFirstFrameRendered;
    _localRenderer.onFirstFrameRendered = () {
      previousCallback?.call();
      if (!firstFrame.isCompleted) firstFrame.complete();
    };
    try {
      await _bindLocalRenderer(track);
      await firstFrame.future.timeout(const Duration(milliseconds: 2500));
      return true;
    } on TimeoutException {
      talker.warning('No frame from the new camera within 2.5s');
      return false;
    } finally {
      _localRenderer.onFirstFrameRendered = previousCallback;
    }
  }

  /// 切换失败
  Future<void> _restoreVideoTrack(
    rtc.RTCRtpSender sender,
    rtc.MediaStreamTrack? track,
  ) async {
    final failed = _videoTrack;
    if (failed != null && !identical(failed, track)) {
      try {
        await _localStream.removeTrack(failed);
      } catch (_) {}
      try {
        await failed.stop();
      } catch (_) {}
    }
    if (track != null) {
      try {
        await _localStream.addTrack(track);
      } catch (error) {
        talker.debug('Failed to re-add the previous video track: $error');
      }
    }
    try {
      await sender.replaceTrack(track);
    } catch (error, stackTrace) {
      talker.error(
        'Failed to restore the previous video track',
        error,
        stackTrace,
      );
    }
    _videoTrack = track;
    _hasVideo = track != null;
    await _bindLocalRenderer(track);
  }

  Future<void> _disposeStream(rtc.MediaStream stream) async {
    try {
      await stream.dispose();
    } catch (error) {
      talker.debug('Failed to dispose the replaced camera stream: $error');
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    for (final track in _localStream.getTracks()) {
      try {
        await track.stop();
      } catch (_) {}
    }
    try {
      await _pc.close();
    } catch (_) {}
    try {
      await _localStream.dispose();
    } catch (_) {}
    try {
      await _localRenderer.dispose();
    } catch (_) {}
    try {
      _remoteRenderer.removeListener(_onRemoteRendererValue);
      await _remoteRenderer.dispose();
    } catch (_) {}
    for (final stream in _replacementStreams) {
      try {
        await stream.dispose();
      } catch (_) {}
    }
    await _candidateController.close();
    await _stateController.close();
    await _remoteTrackController.close();
    try {
      await _pc.dispose();
    } catch (_) {}
  }
}

class RtcVideoPreview extends StatelessWidget {
  final rtc.RTCVideoRenderer renderer;

  const RtcVideoPreview(this.renderer, {super.key});

  @override
  Widget build(BuildContext context) {
    return rtc.RTCVideoView(
      renderer,
      objectFit: rtc.RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
    );
  }
}
