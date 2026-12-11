import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:touchfish_client/services/call_service.dart';
import 'package:touchfish_client/services/call_window_channel.dart';
import 'package:touchfish_client/services/call_window_service.dart';
import 'package:touchfish_client/services/chat_ws_service.dart';
import 'package:touchfish_client/services/rtc_peer.dart';

/// 主引擎侧的假对端。真正的媒体在通话窗口里，这里只记录被调用过什么�?
class _StubRtcPeer implements RtcPeer {
  bool micEnabled = true;
  bool cameraEnabled = true;
  bool disposed = false;
  final List<String> switched = [];

  @override
  Widget? get localVideo => null;

  @override
  Widget? get remoteVideo => null;

  @override
  Stream<Map<String, dynamic>> get onIceCandidate =>
      Stream<Map<String, dynamic>>.empty();

  @override
  Stream<String> get onIceConnectionState => Stream<String>.empty();

  @override
  Stream<void> get onRemoteTrack => Stream<void>.empty();

  @override
  Future<Map<String, dynamic>> createOffer() async => {
    'sdp': 'fake-offer',
    'sdp_type': 'offer',
  };

  @override
  Future<Map<String, dynamic>> createAnswer() async => {
    'sdp': 'fake-answer',
    'sdp_type': 'answer',
  };

  @override
  Future<void> setRemoteDescription(Map<String, dynamic> sdp) async {}

  @override
  Future<void> addCandidate(Map<String, dynamic> candidate) async {}

  @override
  Future<void> setMicEnabled(bool enabled) async => micEnabled = enabled;

  @override
  Future<void> setCameraEnabled(bool enabled) async => cameraEnabled = enabled;

  @override
  Future<List<RtcCameraDevice>> listCameras() async => const [
    RtcCameraDevice(id: 'cam-1', label: 'Front'),
  ];

  @override
  Future<void> switchCamera(String deviceId) async => switched.add(deviceId);

  @override
  Future<void> dispose() async => disposed = true;
}

_StubRtcPeer? _lastPeer;

Future<RtcPeer> _stubPeerFactory({
  required bool videoEnabled,
  List<Map<String, dynamic>>? iceServers,
}) async {
  final peer = _StubRtcPeer();
  _lastPeer = peer;
  return peer;
}

/// 通话窗口那一侧：记录主引擎推过来的消息，并能反过来模拟用户操作�?
class _FakeWindowChannel implements CallWindowChannel {
  final List<Map<String, dynamic>> toWindow = [];
  Future<Object?> Function(MethodCall call)? _handler;

  /// 主引擎推过来的快照（`m: update` 的载荷）�?
  final List<Map<String, dynamic>> snapshots = [];

  Map<String, dynamic> get lastSnapshot => snapshots.last;

  /// 主引擎在窗口里执行过�?P2P 操作�?
  List<String> get peerMethods => [
    for (final message in toWindow)
      if (message['m'] == 'peer') (message['a'] as Map)['method'] as String,
  ];

  @override
  Future<void> setMethodCallHandler(
    Future<Object?> Function(MethodCall call)? handler,
  ) async {
    _handler = handler;
  }

  @override
  Future<T?> invoke<T>(String method, [Object? arguments]) async {
    if (method != 'toWindow' || arguments is! Map) return null;
    final message = arguments.cast<String, dynamic>();
    toWindow.add(message);
    switch (message['m']) {
      case 'update':
        final payload = message['a'];
        if (payload is Map) snapshots.add(payload.cast<String, dynamic>());
        break;
      case 'hello':
        // 窗口收到 hello 就重新报到一次（和真实子引擎的行为一致）
        scheduleMicrotask(
          () => _handler?.call(const MethodCall('toHost', {'m': 'ready'})),
        );
        break;
    }
    return null;
  }

  /// 模拟用户在通话窗口里点了某个按�?/ 关掉了窗口�?
  Future<Object?> send(String method, [Map<String, dynamic>? arguments]) async {
    final handler = _handler;
    if (handler == null) {
      throw StateError('The call window channel is not attached');
    }
    return handler(MethodCall('toHost', {'m': method, 'a': ?arguments}));
  }
}

/// 被测单例（每个测试前后都会重置）�?
CallWindowService get windowService => CallWindowService.instance;

CallWindowArguments _testArguments() => const CallWindowArguments(
  locale: 'zh',
  seedColor: 0xFF4A7BF7,
  darkMode: true,
);

void main() {
  late List<Map<String, dynamic>> packets;
  late StreamController<ChatWsEvent> events;
  late _FakeWindowChannel channel;
  late int openedWindows;

  setUp(() {
    CallService.resetForTesting();
    windowService.resetForTesting();
    // CI 跑在 Linux 上，isSupported 默认�?false
    CallWindowService.debugSupportsWindows = true;
    packets = [];
    openedWindows = 0;
    _lastPeer = null;
    channel = _FakeWindowChannel();
    events = StreamController<ChatWsEvent>.broadcast();
    CallService.instance.configureForTesting(
      sender: (packet) {
        packets.add(packet);
        return true;
      },
      eventStream: events.stream,
      iceServersFetcher: () async => null,
    );
    windowService
      ..debugBuildArguments = _testArguments
      ..debugChannelFactory = () async {
        openedWindows++;
        return channel;
      }
      ..bind(peerFactory: _stubPeerFactory);
  });

  tearDown(() {
    windowService.resetForTesting();
    CallWindowService.debugSupportsWindows = null;
    CallService.resetForTesting();
    events.close();
  });

  test('opening the call window pushes the current call state', () async {
    expect(await windowService.openForPeer(42), isTrue);
    expect(windowService.ownsActiveCall, isTrue);
    expect(openedWindows, 1);

    final snapshot = channel.lastSnapshot;
    expect(snapshot['state'], RtcCallState.idle.name);
    expect(snapshot['peerUid'], 42);
    expect(snapshot['peerName'], 'UID 42');
    expect(snapshot['micEnabled'], isTrue);
  });

  test('call state changes reach the window', () async {
    await windowService.openForPeer(42);
    expect(await CallService.instance.startCall(42), isTrue);

    await pumpEventQueue();
    expect(channel.lastSnapshot['state'], RtcCallState.outgoing.name);
    expect(channel.lastSnapshot['peerUid'], 42);
    expect(packets.single['type'], 'call.invite');
  });

  test('buttons in the window drive the call service', () async {
    await windowService.openForPeer(42);
    await CallService.instance.startCall(42);

    await channel.send('toggleMute');
    expect(_lastPeer!.micEnabled, isFalse);
    await pumpEventQueue();
    expect(channel.lastSnapshot['micEnabled'], isFalse);

    final cameras = await channel.send('listCameras');
    expect(cameras, [
      {'id': 'cam-1', 'label': 'Front'},
    ]);
    await channel.send('switchCamera', {'deviceId': 'cam-2'});
    expect(_lastPeer!.switched, ['cam-2']);

    await channel.send('hangup');
    expect(CallService.instance.state, RtcCallState.ended);
    await pumpEventQueue();
    expect(channel.lastSnapshot['state'], RtcCallState.ended.name);
  });

  test('closing the window hangs up and frees the session', () async {
    await windowService.openForPeer(42);
    await CallService.instance.startCall(42);

    await channel.send('close');
    expect(CallService.instance.state, RtcCallState.idle);
    expect(windowService.ownsActiveCall, isFalse);

    // 下一次通话要重新开窗（并重新走 hello / ready 握手�?
    expect(await windowService.openForPeer(7), isTrue);
    expect(openedWindows, 2);
    expect(channel.lastSnapshot['peerUid'], 7);
  });

  test('unsupported platforms keep the call in the main window', () async {
    CallWindowService.debugSupportsWindows = false;
    windowService.bind();
    expect(await windowService.openForPeer(42), isFalse);
    expect(openedWindows, 0);
    expect(windowService.ownsActiveCall, isFalse);
  });
}
