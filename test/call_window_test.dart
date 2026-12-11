import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:touchfish_client/services/call_window_bridge.dart';
import 'package:touchfish_client/services/call_window_channel.dart';
import 'package:touchfish_client/services/call_window_session.dart';
import 'package:touchfish_client/services/rtc_peer.dart';

/// 通话窗口引擎里的假 PeerConnection：只记下被调了什么。
class _FakeRtcPeer implements RtcPeer {
  final _ice = StreamController<Map<String, dynamic>>.broadcast();

  bool disposed = false;
  bool? micEnabled;
  bool? cameraEnabled;
  String? switchedCamera;

  void emitIce(Map<String, dynamic> candidate) => _ice.add(candidate);

  @override
  Widget? get localVideo => null;

  @override
  Widget? get remoteVideo => null;

  @override
  Stream<Map<String, dynamic>> get onIceCandidate => _ice.stream;

  @override
  Stream<String> get onIceConnectionState => const Stream.empty();

  @override
  Stream<void> get onRemoteTrack => const Stream.empty();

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
  Future<void> setMicEnabled(bool enabled) async {
    micEnabled = enabled;
  }

  @override
  Future<void> setCameraEnabled(bool enabled) async {
    cameraEnabled = enabled;
  }

  @override
  Future<List<RtcCameraDevice>> listCameras() async => const [
    RtcCameraDevice(id: 'cam-1', label: 'Front'),
  ];

  @override
  Future<void> switchCamera(String deviceId) async {
    switchedCamera = deviceId;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await _ice.close();
  }
}

/// 一对互通的通道：`invoke` 打到对端注册的处理函数上，方向与真机一致。
class _FakeChannelPair {
  _FakeChannelPair() {
    host.other = window;
    window.other = host;
  }

  final _FakeCallWindowChannel host = _FakeCallWindowChannel();
  final _FakeCallWindowChannel window = _FakeCallWindowChannel();
}

class _FakeCallWindowChannel implements CallWindowChannel {
  _FakeCallWindowChannel? other;

  /// 本端收到的消息（对端 `invoke` 过来的）。
  final List<Map<String, dynamic>> received = [];

  Future<Object?> Function(MethodCall call)? handler;

  @override
  Future<void> setMethodCallHandler(
    Future<Object?> Function(MethodCall call)? handler,
  ) async {
    this.handler = handler;
  }

  @override
  Future<T?> invoke<T>(String method, [Object? arguments]) async {
    final target = other?.handler;
    if (target == null) {
      // 对端还没注册处理函数：真实插件这里也会抛
      throw PlatformException(code: 'CHANNEL_UNREGISTERED');
    }
    if (arguments is Map) {
      other!.received.add(arguments.cast<String, dynamic>());
    }
    final result = await target(MethodCall(method, arguments));
    return result as T?;
  }
}

void main() {
  late _FakeChannelPair pair;
  late _FakeRtcPeer fakePeer;
  late CallWindowBridge bridge;
  late CallWindowSession session;

  Future<RtcPeer> fakeFactory({
    required bool videoEnabled,
    List<Map<String, dynamic>>? iceServers,
  }) async => fakePeer;

  void createEnds() {
    pair = _FakeChannelPair();
    fakePeer = _FakeRtcPeer();
    session = CallWindowSession(pair.host);
    bridge = CallWindowBridge(
      channel: pair.window,
      peerFactory: fakeFactory,
      readyRetryInterval: const Duration(milliseconds: 5),
      readyAttempts: 200,
    );
  }

  setUp(createEnds);

  tearDown(() async {
    await bridge.dispose();
    await session.dispose();
  });

  test('window arguments survive a JSON round trip', () {
    const arguments = CallWindowArguments(
      locale: 'zh',
      seedColor: 0xFF4A7BF7,
      darkMode: false,
      fontFamily: 'Noto Sans SC',
    );

    final parsed = CallWindowArguments.tryParse(arguments.encode());

    expect(parsed, isNotNull);
    expect(parsed!.locale, 'zh');
    expect(parsed.seedColor, 0xFF4A7BF7);
    expect(parsed.darkMode, isFalse);
    expect(parsed.fontFamily, 'Noto Sans SC');
  });

  test('only call windows parse as call windows', () {
    expect(CallWindowArguments.tryParse(''), isNull);
    expect(CallWindowArguments.tryParse('not json'), isNull);
    expect(CallWindowArguments.tryParse('{"businessId":"forum"}'), isNull);
    expect(
      CallWindowArguments.matches(
        const CallWindowArguments(
          locale: 'en',
          seedColor: 0xFF000000,
          darkMode: true,
        ).encode(),
      ),
      isTrue,
    );
  });

  test('the ready handshake tolerates a host that attaches late', () async {
    await bridge.attach();
    final ready = bridge.announceReady();
    // 主引擎先建窗口、后挂通道 —— 窗口这边的第一次 ready 会打空
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await session.attach();

    expect(await ready, isTrue);
    expect(session.isReady, isTrue);
  });

  test('host and window speak the same protocol', () async {
    final actions = <String>[];
    var closedCount = 0;
    session
      ..onAction = (action, arguments) async {
        actions.add(action);
        return 'ok';
      }
      ..onClosed = () => closedCount++;

    await bridge.attach();
    await session.attach();
    await bridge.announceReady();
    expect(session.isReady, isTrue);

    // 状态只有主引擎有，窗口照抄
    var snapshotChanges = 0;
    bridge.onSnapshotChanged = () => snapshotChanges++;
    await session.pushSnapshot({
      'state': 'incoming',
      'peerUid': 42,
      'peerName': 'Peer 42',
      'micEnabled': true,
      'cameraEnabled': true,
    });
    expect(snapshotChanges, 1);
    expect(bridge.snapshot['state'], 'incoming');
    expect(bridge.snapshot['peerUid'], 42);

    // 媒体在窗口引擎里创建，主引擎只是转发指令
    expect(bridge.peer.hasPeer, isFalse);
    await session.peerCall('init', {'videoEnabled': true});
    expect(bridge.peer.hasPeer, isTrue);
    expect(await session.peerCall('offer'), {
      'sdp': 'fake-offer',
      'sdp_type': 'offer',
    });

    await session.peerCall('mic', {'enabled': false});
    await session.peerCall('camera', {'enabled': false});
    expect(fakePeer.micEnabled, isFalse);
    expect(fakePeer.cameraEnabled, isFalse);
    expect(await session.peerCall('cameras'), [
      {'id': 'cam-1', 'label': 'Front'},
    ]);

    // 窗口里的按钮回给主引擎
    expect(await bridge.sendAction('accept'), 'ok');
    expect(actions, ['accept']);

    // PeerConnection 的事件要走回主引擎（建连接、判故障都靠它）
    final candidates = <Map<String, dynamic>>[];
    session.onIceCandidate.listen(candidates.add);
    fakePeer.emitIce({'candidate': 'candidate:1', 'sdpMLineIndex': 0});
    await pumpEventQueue();
    expect(candidates, [
      {'candidate': 'candidate:1', 'sdpMLineIndex': 0},
    ]);

    // 关窗口 = 挂断，并且本地媒体要放掉
    await bridge.notifyClosed();
    expect(closedCount, 1);
    expect(fakePeer.disposed, isTrue);
    expect(bridge.peer.hasPeer, isFalse);
  });

  test('a host that attaches late can ask the window to report ready again', () async {
    final localPair = _FakeChannelPair();
    final localBridge = CallWindowBridge(
      channel: localPair.window,
      peerFactory: fakeFactory,
      readyRetryInterval: const Duration(milliseconds: 5),
      readyAttempts: 1,
    );
    final localSession = CallWindowSession(localPair.host);
    addTearDown(() async {
      await localBridge.dispose();
      await localSession.dispose();
    });

    await localBridge.attach();
    // 窗口启动时主引擎还没挂监听：这一声 ready 打空，窗口放弃了
    expect(await localBridge.announceReady(), isFalse);
    expect(localSession.isReady, isFalse);

    // 主引擎复用这个窗口：挂上监听后再敲一下，窗口重新报到
    await localSession.attach();
    await localSession.requestReady();
    await localSession.waitReady(timeout: const Duration(seconds: 2));
    expect(localSession.isReady, isTrue);
  });

  test(
    'peer instructions before init fail loudly and unknown ones are ignored',
    () async {
      await expectLater(
        bridge.peer.handle('offer', const {}),
        throwsStateError,
      );
      expect(await bridge.peer.handle('nonsense', const {}), isNull);
      expect(
        await bridge.handleMessage(const MethodCall('notToWindow')),
        isNull,
      );
    },
  );
}
