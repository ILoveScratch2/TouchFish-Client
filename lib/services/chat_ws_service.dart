import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../utils/talker.dart';
import 'api/tf_api_client.dart';
import 'api/tf_crypto.dart';
import 'auth_state.dart';

enum ChatWsState { disconnected, connecting, connected, authenticated }

enum ChatWsPingAction {
  /// 连接仍活跃/尚未判超时
  /// 照常发 PING。
  send,

  /// 判定为半开连接
  reconnect,

  /// 服务器从不回应 PING
  /// 停止主动心跳
  passive,
}

/// 根据"距上次收到任何入站帧多久决定
ChatWsPingAction decideChatWsPingAction({
  required Duration idleFor,
  required int pongReplies,
  required Duration timeout,
}) {
  if (idleFor <= timeout) return ChatWsPingAction.send;
  if (pongReplies == 0) return ChatWsPingAction.passive;
  return ChatWsPingAction.reconnect;
}

class ChatWsService extends ChangeNotifier {
  static ChatWsService? _instance;
  static ChatWsService get instance => _instance ??= ChatWsService._();
  ChatWsService._();

  ChatWsState _state = ChatWsState.disconnected;
  ChatWsState get state => _state;

  /// 当前限流窗口内已经尝试过的重连次数
  int get reconnectAttempt => _reconnectCount < 0
      ? 0
      : (_reconnectCount > _maxReconnectsPerMinute
            ? _maxReconnectsPerMinute
            : _reconnectCount);
  int get maxReconnectsPerMinute => _maxReconnectsPerMinute;
  int? _authenticatedUid;
  bool get isAuthenticated =>
      _state == ChatWsState.authenticated &&
      _authenticatedUid == AuthState.instance.uid;

  WebSocketChannel? _channel;
  Uint8List? _sessionAesKey;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  StreamSubscription? _subscription;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _intentionalClose = false;
  int _connectionGeneration = 0;

  /// 最近一次 WS 鉴权被拒的原因码（服务端 AUTH.FAILED.error）。
  /// 与 HTTP 侧的 AUTH_SESSION_* 对齐，交给 AuthState 判定是否被踢下线。
  String? _lastAuthFailureCode;

  // 曼巴精神！永不言弃！
  static const int _maxReconnectsPerMinute = 5;
  static const Duration _baseReconnectDelay = Duration(milliseconds: 500);
  static const Duration _maxReconnectDelay = Duration(seconds: 30);
  static const Duration _rateLimitWindow = Duration(minutes: 1);
  static const Duration _pingInterval = Duration(seconds: 50);
  // 连续两个心跳周期都没有 PONG
  static const Duration _pongTimeout = Duration(seconds: 110);
  int _reconnectCount = 0;
  DateTime? _reconnectWindowStart;
  DateTime? _lastPongAt;
  int _pongReplies = 0;
  bool _pingUnsupported = false;

  final StreamController<ChatWsEvent> _eventController =
      StreamController<ChatWsEvent>.broadcast();
  Stream<ChatWsEvent> get eventStream => _eventController.stream;

  Completer<bool>? _authCompleter;
  Future<bool>? _connectFuture;

  /// Connect to WebSocket, perform RSA+AES handshake, authenticate.
  ///
  /// 启动、进入会话、重连定时器三处都会调用它，并发建连会留下
  /// 两条 channel / 两份 stream 订阅（旧订阅被覆盖但不会 cancel）。
  Future<bool> connect() {
    final pending = _connectFuture;
    if (pending != null) return pending;
    _intentionalClose = false;
    _reconnectTimer?.cancel();
    final generation = ++_connectionGeneration;
    // 存进字段的就是返回给调用方的那个 future：清除时只清自己那一次，
    // 也不会出现「上一次的旧结果被当成这一次的建连结果」。
    late final Future<bool> future;
    future = Future<bool>.microtask(() => _connectInternal(generation))
        .whenComplete(() {
          if (identical(_connectFuture, future)) _connectFuture = null;
        });
    _connectFuture = future;
    return future;
  }

  Future<bool> _connectInternal(int generation) async {
    var connected = false;
    try {
      connected = await _connectUnchecked(generation);
    } finally {
      if (!connected &&
          generation == _connectionGeneration &&
          _state == ChatWsState.connecting) {
        talker.warning(
          'ChatWsService: connect() exited without settling state, resetting',
        );
        _disconnectCleanup();
      }
    }
    return connected;
  }

  Future<bool> _connectUnchecked(int generation) async {
    if (generation != _connectionGeneration) return false;
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    final jwtMode = AuthState.instance.isJwtMode;
    if (uid == null) return false;
    if (!jwtMode && password == null) return false;

    _ensureConnectivityWatch();
    final hasNetwork = await _hasNetworkConnectivity();
    if (generation != _connectionGeneration || uid != AuthState.instance.uid) {
      return false;
    }
    if (!hasNetwork) {
      talker.info('ChatWsService connect refused: no network connectivity');
      _setState(ChatWsState.disconnected);
      _scheduleReconnect();
      return false;
    }

    if (_state == ChatWsState.authenticated && _authenticatedUid == uid) {
      return true;
    }
    if (_state == ChatWsState.connecting) return false;
    if (_state != ChatWsState.disconnected || _authenticatedUid != null) {
      _teardownForReconnect();
    }

    _setState(ChatWsState.connecting);

    try {
      final host = await _resolveHost();
      final tcpPort = await TfApiClient.instance.resolveTcpPort();
      final tryWss = await TfApiClient.instance.shouldTryWss();
      var reloginAttempted = false;
      for (final uri in candidateWebSocketUris(host, tcpPort, tryWss: tryWss)) {
        if (generation != _connectionGeneration ||
            uid != AuthState.instance.uid) {
          return false;
        }
        var result = await _connectToCandidate(uri, uid, password, generation);
        if (generation != _connectionGeneration) return false;
        if (result == _CandidateConnectionResult.authenticationFailed &&
            AuthState.instance.isJwtMode &&
            !reloginAttempted) {
          reloginAttempted = true;
          if (await AuthState.instance.relogin(_lastAuthFailureCode) &&
              generation == _connectionGeneration &&
              uid == AuthState.instance.uid) {
            result = await _connectToCandidate(uri, uid, password, generation);
          }
        }
        if (result == _CandidateConnectionResult.authenticated) {
          return true;
        }
        if (result == _CandidateConnectionResult.authenticationFailed) {
          break;
        }
      }
    } catch (error, stackTrace) {
      talker.error(
        'ChatWsService failed to resolve the server endpoint',
        error,
        stackTrace,
      );
    }

    if (generation != _connectionGeneration) return false;
    if (_state != ChatWsState.authenticated) {
      _disconnectCleanup();
    }
    _scheduleReconnect();
    return false;
  }

  static String _buildAuthLoginPayload(int uid, String? password) {
    if (AuthState.instance.isJwtMode) {
      return jsonEncode({
        'type': 'AUTH.LOGIN',
        'token': AuthState.instance.token,
      });
    }
    return jsonEncode({'type': 'AUTH.LOGIN', 'uid': uid, 'password': password});
  }

  @visibleForTesting
  static List<Uri> candidateWebSocketUris(
    String host,
    int port, {
    bool tryWss = true,
  }) => [
    if (tryWss) Uri(scheme: 'wss', host: host, port: port),
    Uri(scheme: 'ws', host: host, port: port),
  ];

  Future<_CandidateConnectionResult> _connectToCandidate(
    Uri uri,
    int uid,
    String? password,
    int generation,
  ) async {
    WebSocketChannel? candidateChannel;
    bool isCurrent() => generation == _connectionGeneration;
    _lastAuthFailureCode = null;
    try {
      _setState(ChatWsState.connecting);
      if (!isCurrent()) return _CandidateConnectionResult.connectionFailed;
      talker.info('ChatWsService connecting to $uri');
      final channel = WebSocketChannel.connect(uri);
      candidateChannel = channel;
      await channel.ready.timeout(const Duration(seconds: 5));
      if (!isCurrent()) {
        channel.sink.close().ignore();
        return _CandidateConnectionResult.connectionFailed;
      }

      _channel = channel;
      var closed = false;
      var transportFailed = false;
      final completer = Completer<bool>();
      _authCompleter = completer;
      _subscription = channel.stream.listen(
        (data) {
          if (identical(_channel, channel)) _onData(data);
        },
        onError: (Object error) {
          transportFailed = true;
          if (identical(_channel, channel)) _onError(error);
        },
        onDone: () {
          closed = true;
          if (identical(_channel, channel)) _onDone();
        },
        cancelOnError: false,
      );
      _setState(ChatWsState.connected);
      if (!isCurrent()) return _CandidateConnectionResult.connectionFailed;

      final pubKey = await TfApiClient.instance.getRsaPublicKey();
      if (!isCurrent() || uid != AuthState.instance.uid) {
        if (isCurrent()) _disconnectCleanup();
        return _CandidateConnectionResult.connectionFailed;
      }
      if (closed) {
        _disconnectCleanup();
        return _CandidateConnectionResult.connectionFailed;
      }
      final aesKey = TfCrypto.generateAesKey();
      _sessionAesKey = aesKey;
      final encryptedAesKey = TfCrypto.rsaEncrypt(aesKey, pubKey);
      channel.sink.add(
        jsonEncode({
          'type': 'REQ.UPDATE_AES_KEY',
          'aes_key': base64.encode(encryptedAesKey),
        }),
      );
      _sendEncrypted(_buildAuthLoginPayload(uid, password));

      final success = await completer.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          transportFailed = true;
          talker.warning('ChatWsService auth timeout for $uri');
          return false;
        },
      );
      if (!isCurrent()) return _CandidateConnectionResult.connectionFailed;
      _authCompleter = null;

      if (transportFailed ||
          uid != AuthState.instance.uid ||
          (success && closed)) {
        _disconnectCleanup();
        return _CandidateConnectionResult.connectionFailed;
      }
      if (!success) {
        _disconnectCleanup();
        return _CandidateConnectionResult.authenticationFailed;
      }

      _authenticatedUid = uid;
      _setState(ChatWsState.authenticated);
      if (!isCurrent()) return _CandidateConnectionResult.connectionFailed;
      _lastPongAt = DateTime.now();
      _pongReplies = 0;
      _pingUnsupported = false;
      _reconnectCount = 0;
      _reconnectWindowStart = null;
      _startPing();
      talker.info(
        'ChatWsService authenticated over ${uri.scheme.toUpperCase()}',
      );
      return _CandidateConnectionResult.authenticated;
    } catch (error, stackTrace) {
      talker.warning(
        'ChatWsService ${uri.scheme.toUpperCase()} connection failed',
        error,
        stackTrace,
      );
      if (candidateChannel != null && !identical(_channel, candidateChannel)) {
        candidateChannel.sink.close().ignore();
      }
      if (isCurrent()) _disconnectCleanup();
      return _CandidateConnectionResult.connectionFailed;
    }
  }

  void _onData(dynamic data) {
    String text;
    if (data is String) {
      text = data;
    } else if (data is List<int>) {
      try {
        text = utf8.decode(data);
      } on FormatException {
        return;
      }
    } else {
      return;
    }

    _touchLiveness();

    // Try to decrypt as {"iv": "...", "content": "..."} JSON
    if (_sessionAesKey != null) {
      final decrypted = _tryDecrypt(text);
      if (decrypted != null) {
        try {
          final data = jsonDecode(decrypted) as Map<String, dynamic>;
          _processPacket(data);
          return;
        } catch (_) {}
      }
    }

    // Plain JSON (used during REQ.UPDATE_AES_KEY handshake - no response needed)
    try {
      final parsed = jsonDecode(text);
      if (parsed is Map<String, dynamic>) {
        final type = parsed['type'];
        if (type == 'AUTH.LOGIN_SUCCEEDED') {
          _completeAuthentication(true);
          _touchLiveness();
        } else if (type == 'PONG') {
          _pongReplies++;
          _touchLiveness();
        }
      }
    } catch (_) {}
  }

  void _touchLiveness() {
    _lastPongAt = DateTime.now();
  }

  void _onError(Object error) {
    talker.error('ChatWsService stream error', error);
    final wasAuthenticated = _state == ChatWsState.authenticated;
    _completeAuthentication(false);
    if (wasAuthenticated) {
      _teardownForReconnect();
      _scheduleReconnect();
    }
  }

  void _onDone() {
    talker.info('ChatWsService stream closed');
    _completeAuthentication(false);
    if (_state == ChatWsState.authenticated) {
      _scheduleReconnect();
    }
  }

  void _processPacket(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    if (type == null) return;

    if (type == 'AUTH.FAILED') {
      // 服务端在关闭连接前给出的吊销原因（session_revoked / session_replaced /
      // session_terminated）。要和 HTTP 侧一样带上原因，否则重登会退化成
      // "密码静默重登"，用户既看不到提示、也会立刻占回被踢掉的配额。
      final error = data['error'];
      if (error is String && error.isNotEmpty) {
        _lastAuthFailureCode = error;
      }
      _completeAuthentication(false);
      return;
    }

    if (type == 'AUTH.LOGIN_SUCCEEDED') {
      _completeAuthentication(true);
      return;
    }

    if (type == 'PONG') {
      _pongReplies++;
      _touchLiveness();
      return;
    }

    if (_authenticatedUid == null ||
        _authenticatedUid != AuthState.instance.uid) {
      talker.warning(
        'ChatWsService discarded packet from stale uid=$_authenticatedUid',
      );
      return;
    }

    if (type == 'NOTIFICATION.NEW' || type == 'NOTIFICATION.EPHEMERAL') {
      final notif = data['notification'] as Map<String, dynamic>?;
      if (notif != null) {
        final ts = (notif['time_stamp'] as num?)?.toDouble();
        _eventController.add(
          ChatWsEvent(
            type: type,
            notification: notif,
            timeStamp: ts ?? DateTime.now().millisecondsSinceEpoch / 1000.0,
          ),
        );
      }
      return;
    }

    if (type == 'MESSAGE.NEW' ||
        type == 'MESSAGE.RECALLED' ||
        type == 'MESSAGE.EDITED') {
      final message = data['message'] as Map<String, dynamic>?;
      if (message != null) {
        _eventController.add(
          ChatWsEvent(
            type: type,
            notification: message,
            timeStamp: DateTime.now().millisecondsSinceEpoch / 1000.0,
          ),
        );
      }
      return;
    }

    // Forward other typed events (message.ack, message.read, typing.*)
    _eventController.add(
      ChatWsEvent(
        type: type,
        notification: data,
        timeStamp: DateTime.now().millisecondsSinceEpoch / 1000.0,
      ),
    );
  }

  void _completeAuthentication(bool success) {
    final completer = _authCompleter;
    if (completer != null && !completer.isCompleted) {
      completer.complete(success);
    }
  }

  /// Send an AES-encrypted payload containing base64 IV and content fields.
  void _sendEncrypted(String plainJson) {
    if (_sessionAesKey == null || _channel == null) return;
    final iv = TfCrypto.generateIv();
    final encrypted = TfCrypto.aesEncrypt(plainJson, _sessionAesKey!, iv);
    final payload = jsonEncode({
      'iv': base64.encode(iv),
      'content': base64.encode(encrypted),
    });
    _channel!.sink.add(payload);
  }

  /// Try to decrypt a {"iv": "...", "content": "..."} JSON message
  String? _tryDecrypt(String text) {
    if (_sessionAesKey == null) return null;
    try {
      final wrapper = jsonDecode(text);
      if (wrapper is! Map<String, dynamic>) return null;
      final ivB64 = wrapper['iv'];
      final contentB64 = wrapper['content'];
      if (ivB64 is! String || contentB64 is! String) return null;
      final iv = base64.decode(ivB64);
      final ct = base64.decode(contentB64);
      return TfCrypto.aesDecrypt(
        Uint8List.fromList(ct),
        _sessionAesKey!,
        Uint8List.fromList(iv),
      );
    } catch (_) {
      return null;
    }
  }

  Future<String> _resolveHost() async {
    // Delegate to TfApiClient so the WebSocket host resolution matches the
    // HTTP API host resolution. This is important on mobile where 127.0.0.1
    // points to the device itself, not the development machine.
    return TfApiClient.instance.resolveServerHost();
  }

  void _startPing() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(_pingInterval, (_) {
      if (_state != ChatWsState.authenticated || _channel == null) return;
      final lastActivity = _lastPongAt ?? DateTime.now();
      final action = decideChatWsPingAction(
        idleFor: DateTime.now().difference(lastActivity),
        pongReplies: _pongReplies,
        timeout: _pongTimeout,
      );
      switch (action) {
        case ChatWsPingAction.passive:
          if (!_pingUnsupported) {
            _pingUnsupported = true;
            talker.info(
              'ChatWsService: server never answered PING, switching to passive '
              'liveness detection',
            );
          }
          return;
        case ChatWsPingAction.reconnect:
          // 半开连接
          talker.warning(
            'ChatWsService: no inbound frame for '
            '${_pongTimeout.inSeconds}s, reconnecting',
          );
          _teardownForReconnect();
          _scheduleReconnect();
          return;
        case ChatWsPingAction.send:
          try {
            _sendEncrypted(jsonEncode({'type': 'PING'}));
          } catch (_) {}
      }
    });
  }

  void _disconnectCleanup() {
    _completeAuthentication(false);
    _authCompleter = null;
    _subscription?.cancel();
    _subscription = null;
    _channel?.sink.close().ignore();
    _channel = null;
    _sessionAesKey = null;
    _authenticatedUid = null;
    _lastPongAt = null;
    _pongReplies = 0;
    _pingUnsupported = false;
    _pingTimer?.cancel();
    _setState(ChatWsState.disconnected);
  }

  Future<bool> _hasNetworkConnectivity() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  void _ensureConnectivityWatch() {
    _connectivitySubscription ??= Connectivity().onConnectivityChanged.listen(
      (results) {
        final hasNetwork = results.any((r) => r != ConnectivityResult.none);
        if (!hasNetwork) {
          talker.info('ChatWsService: network lost, pausing reconnect');
          _reconnectTimer?.cancel();
          _reconnectTimer = null;
          _cancelConnectionAttempt();
        } else if (_state == ChatWsState.disconnected &&
            _connectFuture == null &&
            !_intentionalClose) {
          talker.info('ChatWsService: network restored, reconnecting');
          _scheduleReconnect();
        }
      },
      onError: (Object error) {
        talker.warning('ChatWsService connectivity watch failed', error);
      },
    );
  }

  void _scheduleReconnect() {
    if (_intentionalClose) return;
    // 同一时刻只保留一个重连定时器：connect() 失败与 _onDone 可能先后触发
    if (_reconnectTimer?.isActive ?? false) return;
    _disconnectCleanup();

    final now = DateTime.now();
    if (_reconnectWindowStart == null ||
        now.difference(_reconnectWindowStart!) >= _rateLimitWindow) {
      _reconnectWindowStart = now;
      _reconnectCount = 0;
    }
    _reconnectCount++;

    if (_reconnectCount > _maxReconnectsPerMinute) {
      talker.warning(
        'ChatWsService reconnect limit reached '
        '($_maxReconnectsPerMinute/min), retrying in 30s',
      );
      _reconnectTimer?.cancel();
      _reconnectTimer = Timer(const Duration(seconds: 30), () {
        if (_intentionalClose) return;
        _reconnectWindowStart = null;
        _reconnectCount = 0;
        connect();
      });
      return;
    }

    final backoffMs =
        (_baseReconnectDelay.inMilliseconds * (1 << (_reconnectCount - 1)))
            .clamp(
              _baseReconnectDelay.inMilliseconds,
              _maxReconnectDelay.inMilliseconds,
            );
    final jitter = Random().nextInt(200) - 100;
    final delayMs = (backoffMs + jitter).clamp(
      100,
      _maxReconnectDelay.inMilliseconds,
    );
    talker.info(
      'ChatWsService reconnecting in ${delayMs}ms (attempt $_reconnectCount)',
    );
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!_intentionalClose) connect();
    });
  }

  void _setState(ChatWsState s) {
    if (_state != s) {
      _state = s;
      notifyListeners();
    }
  }

  // --- Public API ---

  Future<bool> sendTextMessage(
    String sendToUid,
    String text, {
    int quote = -1,
    String? clientMid,
  }) {
    if (!isAuthenticated) return Future.value(false);
    try {
      final payload = <String, dynamic>{
        'type': 'message.plain',
        'content': {'plain': text, 'send_to': 'U$sendToUid', 'quote': quote},
      };
      if (clientMid != null) payload['client_mid'] = clientMid;
      _sendEncrypted(jsonEncode(payload));
      return Future.value(true);
    } catch (e) {
      talker.error('sendTextMessage error', e);
      return Future.value(false);
    }
  }

  Future<bool> sendGroupTextMessage(
    int gid,
    String text, {
    int quote = -1,
    String? clientMid,
  }) {
    if (!isAuthenticated) return Future.value(false);
    try {
      final payload = <String, dynamic>{
        'type': 'message.plain',
        'content': {'plain': text, 'send_to': 'G$gid', 'quote': quote},
      };
      if (clientMid != null) payload['client_mid'] = clientMid;
      _sendEncrypted(jsonEncode(payload));
      return Future.value(true);
    } catch (e) {
      talker.error('sendGroupTextMessage error', e);
      return Future.value(false);
    }
  }

  Future<bool> sendFileMessage(
    String sendToUid,
    String fileHash, {
    int quote = -1,
    String? clientMid,
    int? durationMs,
  }) {
    if (!isAuthenticated) return Future.value(false);
    try {
      final payload = <String, dynamic>{
        'type': 'message.file',
        'content': {
          'send_to': 'U$sendToUid',
          'quote': quote,
          'file_hashes': fileHash,
          'duration_ms': ?durationMs,
        },
      };
      if (clientMid != null) payload['client_mid'] = clientMid;
      _sendEncrypted(jsonEncode(payload));
      return Future.value(true);
    } catch (e) {
      talker.error('sendFileMessage error', e);
      return Future.value(false);
    }
  }

  Future<bool> sendGroupFileMessage(
    int gid,
    String fileHash, {
    int quote = -1,
    String? clientMid,
    int? durationMs,
  }) {
    if (!isAuthenticated) return Future.value(false);
    try {
      final payload = <String, dynamic>{
        'type': 'message.file',
        'content': {
          'send_to': 'G$gid',
          'quote': quote,
          'file_hashes': fileHash,
          'duration_ms': ?durationMs,
        },
      };
      if (clientMid != null) payload['client_mid'] = clientMid;
      _sendEncrypted(jsonEncode(payload));
      return Future.value(true);
    } catch (e) {
      talker.error('sendGroupFileMessage error', e);
      return Future.value(false);
    }
  }

  /// 发送已读回执
  bool sendReadReceipt(String roomId, int lastMid) {
    if (!isAuthenticated) return false;
    if (_channel == null || _sessionAesKey == null) return false;
    try {
      _sendEncrypted(
        jsonEncode({
          'type': 'message.read',
          'room_id': roomId,
          'last_mid': lastMid,
        }),
      );
      return true;
    } catch (e) {
      talker.error('sendReadReceipt error', e);
      return false;
    }
  }

  /// 发送任意加密信令包（用于 call.* 等自定义协议）。
  bool sendEncryptedPacket(Map<String, dynamic> packet) {
    if (!isAuthenticated) return false;
    try {
      _sendEncrypted(jsonEncode(packet));
      return true;
    } catch (e) {
      talker.error('sendEncryptedPacket error', e);
      return false;
    }
  }

  void sendTyping(
    String roomId,
    bool isTyping, {
    String scope = 'typing',
    double? progress,
  }) {
    if (!isAuthenticated) return;
    final payload = <String, dynamic>{
      'type': isTyping ? 'typing.start' : 'typing.stop',
      'room_id': roomId,
      'scope': scope,
      'ts': DateTime.now().millisecondsSinceEpoch,
    };
    if (progress != null && scope == 'uploading') {
      payload['progress'] = progress.clamp(0.0, 1.0);
    }
    _sendEncrypted(jsonEncode(payload));
  }

  Future<void> disconnect() async {
    _intentionalClose = true;
    _reconnectTimer?.cancel();
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
    _cancelConnectionAttempt();
  }

  void _cancelConnectionAttempt() {
    _connectionGeneration++;
    _connectFuture = null;
    _disconnectCleanup();
  }

  /// 仅清理连接资源，不标记主动关闭。
  void _teardownForReconnect() {
    _reconnectTimer?.cancel();
    _disconnectCleanup();
  }

  @override
  void dispose() {
    disconnect();
    _eventController.close();
    super.dispose();
  }
}

enum _CandidateConnectionResult {
  connectionFailed,
  authenticationFailed,
  authenticated,
}

class ChatWsEvent {
  final String type;
  final Map<String, dynamic>? notification;
  final double? timeStamp;

  const ChatWsEvent({required this.type, this.notification, this.timeStamp});
}
