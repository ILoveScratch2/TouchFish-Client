import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';

import '../utils/call_feedback.dart';
import '../utils/l10n.dart';
import '../models/settings_service.dart';
import '../utils/call_presentation.dart';
import '../utils/talker.dart';
import 'sound_service.dart';
import 'app_notification_service.dart';
import 'auth_state.dart';
import 'chat_data_service.dart';
import 'chat_ws_service.dart';
import 'real_rtc_peer.dart';
import 'rtc_peer.dart';
import 'api/tf_api_client.dart';

/// 视频通话信令
///
/// 服务端信令中继
class CallService extends ChangeNotifier {
  CallService._();

  static CallService? _instance;
  static CallService get instance => _instance ??= CallService._();

  /// 呼出方等待接听的时长
  static const Duration defaultRingTimeout = Duration(seconds: 30);

  /// 来电方振铃的时长
  static const Duration defaultIncomingRingTimeout = Duration(seconds: 45);

  static const Duration _connectTimeout = Duration(seconds: 20);

  Duration _ringTimeout = defaultRingTimeout;
  Duration _incomingRingTimeout = defaultIncomingRingTimeout;

  bool Function(Map<String, dynamic> packet) _send = (packet) =>
      ChatWsService.instance.sendEncryptedPacket(packet);

  RtcPeerFactory _peerFactory = RealRtcPeer.create;
  Future<List<Map<String, dynamic>>?> Function() _iceServersFetcher =
      _fetchDefaultIceServers;
  List<Map<String, dynamic>>? _cachedIceServers;

  Stream<ChatWsEvent>? _eventStream;
  bool _initialized = false;

  RtcCallState _state = RtcCallState.idle;
  RtcCallState get state => _state;

  /// 接通前触感
  final CallRingFeedback _ringFeedback = CallRingFeedback(
    enabled: () =>
        SettingsService.instance.getValue<bool>('notifyWithHaptic', true),
  );

  /// 当前这条来电通知的 id
  String? _incomingNotificationId;

  /// 统一状态入口
  void _setState(RtcCallState next) {
    if (_state == next) return;
    _state = next;
    _ringFeedback.sync(next);
    if (next == RtcCallState.incoming) {
      unawaited(SoundService.instance.startCallRingtone());
    } else {
      unawaited(SoundService.instance.stopCallRingtone());
    }
    // 通话期间不放提示音
    SoundService.instance.setCallActive(
      next == RtcCallState.connecting || next == RtcCallState.connected,
    );
    if (next != RtcCallState.incoming) {
      unawaited(
        AppNotificationService.instance.dismissIncomingCall(
          _incomingNotificationId,
        ),
      );
      _incomingNotificationId = null;
    }
  }

  int? _peerUid;
  int? get peerUid => _peerUid;
  int? _lastPeerUid;

  String? _callId;
  String? get callId => _callId;

  RtcPeer? _peer;
  Map<String, dynamic>? _incomingOffer;
  final List<Map<String, dynamic>> _pendingCandidates = [];
  bool _remoteDescriptionApplied = false;

  bool _micEnabled = true;
  bool get micEnabled => _micEnabled;
  bool _cameraEnabled = true;
  bool get cameraEnabled => _cameraEnabled;

  bool _remoteStreamPresent = false;
  bool get remoteStreamPresent => _remoteStreamPresent;

  RtcCallEndReason? _endReason;
  RtcCallEndReason? get endReason => _endReason;

  /// 通话真正建立
  DateTime? _connectedAt;
  DateTime? get connectedAt => _connectedAt;

  /// 本端摄像头预览
  Widget? get localVideo => _peer?.localVideo;

  /// 远端画面
  Widget? get remoteVideo => _peer?.remoteVideo;

  @visibleForTesting
  RtcPeer? get debugPeer => _peer;

  final Random _random = Random();

  Timer? _ringTimer;
  Timer? _incomingTimer;
  Timer? _connectTimer;
  Future<void>? _teardownFuture;

  /// 本次来电开始振铃的时间
  DateTime? _incomingSince;

  late final StreamSubscription _wsSubscription;

  void init() {
    if (_initialized) return;
    _initialized = true;
    final stream = _eventStream ?? ChatWsService.instance.eventStream;
    _wsSubscription = stream.listen(_onWsEvent);
  }

  @visibleForTesting
  void configureForTesting({
    bool Function(Map<String, dynamic> packet)? sender,
    RtcPeerFactory? peerFactory,
    Stream<ChatWsEvent>? eventStream,
    Future<List<Map<String, dynamic>>?> Function()? iceServersFetcher,
    Duration? ringTimeout,
    Duration? incomingRingTimeout,
  }) {
    if (sender != null) _send = sender;
    if (peerFactory != null) _peerFactory = peerFactory;
    if (eventStream != null) _eventStream = eventStream;
    if (iceServersFetcher != null) _iceServersFetcher = iceServersFetcher;
    if (ringTimeout != null) _ringTimeout = ringTimeout;
    if (incomingRingTimeout != null) _incomingRingTimeout = incomingRingTimeout;
    init();
  }

  /// 由独立通话窗口接管媒体：P2P 连接跑在第二个引擎里（Windows）。
  ///
  /// 与 [configureForTesting] 的区别是它属于运行时接线，不需要重置整个服务。
  void attachPeerFactory(RtcPeerFactory factory) {
    _peerFactory = factory;
  }

  @visibleForTesting
  static void resetForTesting() {
    final service = _instance;
    if (service == null) return;
    service._wsSubscription.cancel();
    service._cancelTimers();
    final peer = service._peer;
    service._peer = null;
    if (peer != null) {
      unawaited(peer.dispose());
    }
    service._initialized = false;
    service._eventStream = null;
    service._cachedIceServers = null;
    service._iceServersFetcher = _fetchDefaultIceServers;
    service._peerFactory = RealRtcPeer.create;
    service._setState(RtcCallState.idle);
    service._silenceFeedback();
    service._peerUid = null;
    service._connectedAt = null;
    service._lastPeerUid = null;
    service._callId = null;
    service._incomingOffer = null;
    service._incomingSince = null;
    service._ringTimeout = defaultRingTimeout;
    service._incomingRingTimeout = defaultIncomingRingTimeout;
    service._pendingCandidates.clear();
    service._remoteDescriptionApplied = false;
    service._remoteStreamPresent = false;
    service._endReason = null;
    service._micEnabled = true;
    service._cameraEnabled = true;
    _instance = null;
  }

  /// 呼出视频通话。
  Future<bool> startCall(int peerUid) async {
    if (_state == RtcCallState.ended || _state == RtcCallState.failed) {
      resetFinishedCall();
    }
    if (_state != RtcCallState.idle) return false;
    await _teardownFuture;
    _teardownFuture = null;
    _resetSession();
    _setState(RtcCallState.outgoing);
    _peerUid = peerUid;
    _lastPeerUid = peerUid;
    _callId = _generateCallId();
    _micEnabled = true;
    _cameraEnabled = true;
    _endReason = null;
    final callId = _callId;
    notifyListeners();
    _startRingTimer();
    try {
      final peer = await _peerFactory(
        videoEnabled: true,
        iceServers: await _loadIceServers(),
      );
      if (_state != RtcCallState.outgoing || _callId != callId) {
        await peer.dispose();
        return false;
      }
      _attachPeer(peer);
      final offer = await peer.createOffer();
      _send({
        'type': 'call.invite',
        'call_id': _callId,
        'target_uid': peerUid,
        'payload': offer,
      });
      return true;
    } catch (e, stackTrace) {
      talker.error('CallService.startCall failed', e, stackTrace);
      _sendHangup('error');
      _finishCall(failed: true, reason: RtcCallEndReason.mediaFailed);
      return false;
    }
  }

  /// 接听来电。
  Future<bool> acceptCall() async {
    if (_state != RtcCallState.incoming) return false;
    final offer = _incomingOffer;
    if (offer == null) {
      _finishCall(failed: true, reason: RtcCallEndReason.error);
      return false;
    }
    _cancelTimers();
    _setState(RtcCallState.connecting);
    notifyListeners();
    _startConnectTimer();
    final callId = _callId;
    try {
      final peer = await _peerFactory(
        videoEnabled: true,
        iceServers: await _loadIceServers(),
      );
      if (_state != RtcCallState.connecting || _callId != callId) {
        await peer.dispose();
        return false;
      }
      _attachPeer(peer);
      await peer.setRemoteDescription(offer);
      _remoteDescriptionApplied = true;
      for (final candidate in List.of(_pendingCandidates)) {
        try {
          await peer.addCandidate(candidate);
        } catch (_) {}
      }
      _pendingCandidates.clear();
      final answer = await peer.createAnswer();
      _send({
        'type': 'call.answer',
        'call_id': _callId,
        'target_uid': _peerUid,
        'payload': answer,
      });
      return true;
    } catch (e, stackTrace) {
      talker.error('CallService.acceptCall failed', e, stackTrace);
      _sendHangup('error');
      _finishCall(failed: true, reason: RtcCallEndReason.mediaFailed);
      return false;
    }
  }

  Future<List<Map<String, dynamic>>?> _loadIceServers() async {
    if (_cachedIceServers != null) return _cachedIceServers;
    _cachedIceServers = await _iceServersFetcher();
    return _cachedIceServers;
  }

  static Future<List<Map<String, dynamic>>?> _fetchDefaultIceServers() async {
    try {
      final config = await TfApiClient.instance.fetchServerInfo();
      if (config != null && config.iceServers.isNotEmpty) {
        return config.iceServers;
      }
    } catch (e) {
      talker.warning('Failed to fetch ICE servers; using local defaults', e);
    }
    return null;
  }

  /// 拒绝来电。
  void declineCall() {
    if (_state != RtcCallState.incoming) return;
    _sendHangup('decline');
    _finishCall(failed: false, reason: RtcCallEndReason.hangup);
  }

  /// 挂断 / 取消当前通话。
  void hangup() {
    if (_state == RtcCallState.idle) return;
    final reason = _state == RtcCallState.incoming
        ? 'decline'
        : _state == RtcCallState.outgoing
        ? 'cancel'
        : 'hangup';
    _sendHangup(reason);
    _finishCall(failed: false, reason: RtcCallEndReason.hangup);
  }

  /// Clears the terminal UI state so a new call can be started.
  void resetFinishedCall() {
    if (_state != RtcCallState.ended && _state != RtcCallState.failed) {
      return;
    }
    _setState(RtcCallState.idle);
    _peerUid = null;
    _callId = null;
    _incomingOffer = null;
    _incomingSince = null;
    _pendingCandidates.clear();
    _remoteDescriptionApplied = false;
    _remoteStreamPresent = false;
    _endReason = null;
    _connectedAt = null;
    notifyListeners();
  }

  Future<void> toggleMute() async {
    final peer = _peer;
    if (peer == null) return;
    _micEnabled = !_micEnabled;
    try {
      await peer.setMicEnabled(_micEnabled);
    } catch (e, stackTrace) {
      talker.error('CallService.toggleMute failed', e, stackTrace);
    }
    notifyListeners();
  }

  Future<void> toggleCamera() async {
    final peer = _peer;
    if (peer == null) return;
    _cameraEnabled = !_cameraEnabled;
    try {
      await peer.setCameraEnabled(_cameraEnabled);
    } catch (e, stackTrace) {
      talker.error('CallService.toggleCamera failed', e, stackTrace);
    }
    notifyListeners();
  }

  Future<List<RtcCameraDevice>> listCameras() async {
    final peer = _peer;
    if (peer == null) return const [];
    return peer.listCameras();
  }

  Future<void> switchCamera(String deviceId) async {
    final peer = _peer;
    if (peer == null) return;
    try {
      await peer.switchCamera(deviceId);
    } catch (e, stackTrace) {
      talker.error('CallService.switchCamera failed', e, stackTrace);
      rethrow;
    } finally {
      // 摄像头可能从没有画面变有画面
      // UI 必须重建
      notifyListeners();
    }
  }

  Future<bool> retryCall() async {
    final uid = _lastPeerUid;
    if (uid == null) return false;
    resetFinishedCall();
    return startCall(uid);
  }

  void _sendHangup(String reason) {
    if (_callId != null && _peerUid != null) {
      _send({
        'type': 'call.hangup',
        'call_id': _callId,
        'target_uid': _peerUid,
        'reason': reason,
      });
    }
  }

  void _onWsEvent(ChatWsEvent event) {
    final data = event.notification;
    if (data == null) return;
    switch (event.type) {
      case 'call.invite':
        _onInvite(data);
        break;
      case 'call.answer':
        _onAnswer(data);
        break;
      case 'call.ice':
        _onIce(data);
        break;
      case 'call.hangup':
        _onRemoteHangup(data);
        break;
      case 'call.ack':
        _onAck(data);
        break;
    }
  }

  void _onInvite(Map<String, dynamic> data) {
    final fromUid = data['from_uid'];
    final callId = data['call_id'];
    final payload = data['payload'];
    if (fromUid is! int || callId is! String) return;
    if (payload is! Map<String, dynamic> || payload['sdp'] is! String) {
      _send({
        'type': 'call.hangup',
        'call_id': callId,
        'target_uid': fromUid,
        'reason': 'cancel',
      });
      return;
    }
    if (_state == RtcCallState.idle) {
      _beginIncomingSession(fromUid, callId, payload);
    } else if (!_takeOverStaleSession(fromUid, callId, payload)) {
      _send({
        'type': 'call.hangup',
        'call_id': callId,
        'target_uid': fromUid,
        'reason': 'busy',
      });
      return;
    }
  }

  bool _takeOverStaleSession(
    int fromUid,
    String callId,
    Map<String, dynamic> payload,
  ) {
    if (_peer != null) return false;
    switch (_state) {
      case RtcCallState.ended:
      case RtcCallState.failed:
        resetFinishedCall();
        _beginIncomingSession(fromUid, callId, payload);
        return true;
      case RtcCallState.incoming:
        final samePeer = fromUid == _peerUid;
        final since = _incomingSince;
        final stale =
            since == null ||
            DateTime.now().difference(since) >= _incomingRingTimeout;
        if (!samePeer && !stale) return false;
        _pendingCandidates.clear();
        _remoteDescriptionApplied = false;
        _incomingOffer = null;
        _beginIncomingSession(fromUid, callId, payload);
        return true;
      default:
        return false;
    }
  }

  void _beginIncomingSession(
    int fromUid,
    String callId,
    Map<String, dynamic> payload,
  ) {
    _setState(RtcCallState.incoming);
    _peerUid = fromUid;
    _callId = callId;
    _incomingOffer = payload;
    _incomingSince = DateTime.now();
    _startIncomingTimer();
    _raiseIncomingCallNotification(fromUid, callId);
    notifyListeners();
  }

  /// 来电先发系统通知
  void _raiseIncomingCallNotification(int fromUid, String callId) {
    try {
      _presentIncomingCallNotification(fromUid, callId);
    } catch (error, stackTrace) {
      talker.debug('Skipped the incoming call notification: $error');
      talker.debug('$stackTrace');
    }
  }

  void _presentIncomingCallNotification(int fromUid, String callId) {
    final l10n = currentAppLocalizations();
    final roomId = 'U$fromUid';
    final name = ChatDataService.instance.displayNameForRoom(
      roomId,
      l10n.chatUserFallback('$fromUid'),
    );
    final id = 'call-incoming-$callId';
    // 同一通电话被重新邀请
    final stale = _incomingNotificationId;
    if (stale != null && stale != id) {
      unawaited(AppNotificationService.instance.dismissIncomingCall(stale));
    }
    _incomingNotificationId = id;
    unawaited(
      AppNotificationService.instance.presentIncomingCall(
        id: id,
        title: l10n.callNotificationTitle,
        body: l10n.callNotificationBody(name),
        subtitle: l10n.callIncoming,
        // 不带头像
        route: useFloatingCallPanel ? '/main' : '/call/$fromUid',
      ),
    );
  }

  void _onAnswer(Map<String, dynamic> data) {
    if (_state != RtcCallState.outgoing) return;
    final fromUid = data['from_uid'];
    final callId = data['call_id'];
    final payload = data['payload'];
    if (fromUid != _peerUid || callId != _callId) return;
    if (payload is! Map<String, dynamic> || payload['sdp'] is! String) {
      _finishCall(failed: true, reason: RtcCallEndReason.invalidRequest);
      return;
    }
    _cancelRingTimer();
    _setState(RtcCallState.connecting);
    notifyListeners();
    _startConnectTimer();
    _applyRemote(payload);
  }

  void _onIce(Map<String, dynamic> data) {
    final fromUid = data['from_uid'];
    final callId = data['call_id'];
    final candidate = data['candidate'];
    if (fromUid != _peerUid || callId != _callId) return;
    if (candidate is! Map<String, dynamic>) return;
    final peer = _peer;
    if (peer != null && _remoteDescriptionApplied) {
      unawaited(peer.addCandidate(candidate).catchError((_) {}));
    } else {
      _pendingCandidates.add(candidate);
    }
  }

  void _onRemoteHangup(Map<String, dynamic> data) {
    final fromUid = data['from_uid'];
    final callId = data['call_id'];
    if (fromUid != _peerUid || callId != _callId) return;
    switch (data['reason']) {
      case 'decline':
        _finishCall(failed: true, reason: RtcCallEndReason.declined);
        break;
      case 'busy':
        _finishCall(failed: true, reason: RtcCallEndReason.busy);
        break;
      case 'cancel':
        _finishCall(failed: false, reason: RtcCallEndReason.cancelled);
        break;
      case 'error':
        _finishCall(failed: true, reason: RtcCallEndReason.error);
        break;
      default:
        _finishCall(failed: false, reason: RtcCallEndReason.hangup);
    }
  }

  void _onAck(Map<String, dynamic> data) {
    final callId = data['call_id'];
    if (callId != _callId) return;
    if (data['for'] != 'call.invite') return;
    if (_state != RtcCallState.outgoing) return;
    switch (data['status']) {
      case 'offline':
        _finishCall(failed: true, reason: RtcCallEndReason.offline);
        break;
      case 'not_friends':
        _finishCall(failed: true, reason: RtcCallEndReason.notFriends);
        break;
      case 'rate_limited':
        _finishCall(failed: true, reason: RtcCallEndReason.rateLimited);
        break;
      case 'invalid_target':
      case 'invalid_call_id':
      case 'invalid_request':
        _finishCall(failed: true, reason: RtcCallEndReason.invalidRequest);
        break;
    }
  }

  void _applyRemote(Map<String, dynamic> sdp) async {
    final peer = _peer;
    if (peer == null) return;
    try {
      await peer.setRemoteDescription(sdp);
      _remoteDescriptionApplied = true;
      for (final candidate in List.of(_pendingCandidates)) {
        try {
          await peer.addCandidate(candidate);
        } catch (_) {}
      }
      _pendingCandidates.clear();
    } catch (e, stackTrace) {
      talker.error('CallService._applyRemote failed', e, stackTrace);
      _sendHangup('error');
      _finishCall(failed: true, reason: RtcCallEndReason.connectFailed);
    }
  }

  void _attachPeer(RtcPeer peer) {
    _peer = peer;
    _remoteDescriptionApplied = false;
    peer.onIceCandidate.listen((candidate) {
      final callId = _callId;
      final peerUid = _peerUid;
      if (_state == RtcCallState.idle || callId == null || peerUid == null) {
        return;
      }
      _send({
        'type': 'call.ice',
        'call_id': callId,
        'target_uid': peerUid,
        'candidate': candidate,
      });
    });
    peer.onIceConnectionState.listen(_onPeerIceState);
    peer.onRemoteTrack.listen((_) {
      _remoteStreamPresent = true;
      notifyListeners();
    });
  }

  void _onPeerIceState(String state) {
    switch (state) {
      case 'connected':
      case 'completed':
        _cancelConnectTimer();
        if (_state == RtcCallState.connecting) {
          _setState(RtcCallState.connected);
          _connectedAt ??= DateTime.now();
          notifyListeners();
        }
        break;
      case 'failed':
        if (_state == RtcCallState.connecting ||
            _state == RtcCallState.connected) {
          _sendHangup('error');
          _finishCall(failed: true, reason: RtcCallEndReason.connectFailed);
        }
        break;
    }
  }

  void _startRingTimer() {
    _ringTimer = Timer(_ringTimeout, () {
      if (_state != RtcCallState.outgoing) return;
      _sendHangup('cancel');
      _finishCall(failed: true, reason: RtcCallEndReason.noAnswer);
    });
  }

  void _startIncomingTimer() {
    _cancelIncomingTimer();
    _incomingTimer = Timer(_incomingRingTimeout, () {
      _incomingTimer = null;
      if (_state != RtcCallState.incoming) return;
      _sendHangup('cancel');
      _finishCall(failed: false, reason: RtcCallEndReason.cancelled);
    });
  }

  void _startConnectTimer() {
    _connectTimer = Timer(_connectTimeout, () {
      if (_state != RtcCallState.connecting) return;
      _sendHangup('error');
      _finishCall(failed: true, reason: RtcCallEndReason.connectFailed);
    });
  }

  void _cancelTimers() {
    _cancelRingTimer();
    _cancelIncomingTimer();
    _cancelConnectTimer();
  }

  void _silenceFeedback() {
    _ringFeedback.stop();
    unawaited(SoundService.instance.stopCallRingtone());
    unawaited(
      AppNotificationService.instance.dismissIncomingCall(
        _incomingNotificationId,
      ),
    );
    _incomingNotificationId = null;
  }

  void _cancelRingTimer() {
    _ringTimer?.cancel();
    _ringTimer = null;
  }

  void _cancelIncomingTimer() {
    _incomingTimer?.cancel();
    _incomingTimer = null;
  }

  void _cancelConnectTimer() {
    _connectTimer?.cancel();
    _connectTimer = null;
  }

  void _finishCall({
    required bool failed,
    RtcCallEndReason reason = RtcCallEndReason.hangup,
  }) {
    if (_state == RtcCallState.ended || _state == RtcCallState.failed) {
      return;
    }
    _cancelTimers();
    _silenceFeedback();
    final peer = _peer;
    _peer = null;
    _lastPeerUid = _peerUid;
    _setState(failed ? RtcCallState.failed : RtcCallState.ended);
    _endReason = reason;
    _peerUid = null;
    _callId = null;
    _incomingOffer = null;
    _incomingSince = null;
    _pendingCandidates.clear();
    _remoteDescriptionApplied = false;
    _remoteStreamPresent = false;
    notifyListeners();
    if (peer != null) {
      _teardownFuture = peer.dispose();
    }
  }

  void _resetSession() {
    _cancelTimers();
    _silenceFeedback();
    _connectedAt = null;
    final peer = _peer;
    _peer = null;
    _incomingOffer = null;
    _incomingSince = null;
    _pendingCandidates.clear();
    _remoteDescriptionApplied = false;
    _remoteStreamPresent = false;
    if (peer != null) {
      _teardownFuture = peer.dispose();
    }
  }

  String _generateCallId() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final uid = AuthState.instance.uid?.toString() ?? 'u';
    final nonce = _random.nextInt(0x7fffffff);
    return '$now-$uid-$nonce';
  }
}
