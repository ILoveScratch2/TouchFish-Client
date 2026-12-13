import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:touchfish_client/l10n/app_localizations.dart';
import 'package:touchfish_client/services/call_service.dart';
import 'package:touchfish_client/widgets/incoming_call_overlay.dart';
import 'package:touchfish_client/services/chat_ws_service.dart';
import 'package:touchfish_client/services/rtc_peer.dart';

class FakeRtcPeer implements RtcPeer {
  bool disposeCalled = false;
  Map<String, dynamic>? remoteSdp;
  bool remoteDescriptionApplied = false;
  final List<Map<String, dynamic>> candidates = [];
  bool micEnabled = true;
  bool cameraEnabled = true;

  final _iceController = StreamController<Map<String, dynamic>>.broadcast();
  final _stateController = StreamController<String>.broadcast();
  final _trackController = StreamController<void>.broadcast();

  static Future<RtcPeer> create({
    required bool videoEnabled,
    List<Map<String, dynamic>>? iceServers,
  }) async => FakeRtcPeer();

  void emitIceState(String state) => _stateController.add(state);

  @override
  Widget? get localVideo => null;

  @override
  Widget? get remoteVideo => null;

  @override
  Stream<Map<String, dynamic>> get onIceCandidate => _iceController.stream;

  @override
  Stream<String> get onIceConnectionState => _stateController.stream;

  @override
  Stream<void> get onRemoteTrack => _trackController.stream;

  @override
  Future<Map<String, dynamic>> createOffer() async {
    return {'sdp': 'fake-offer-sdp', 'sdp_type': 'offer'};
  }

  @override
  Future<Map<String, dynamic>> createAnswer() async {
    return {'sdp': 'fake-answer-sdp', 'sdp_type': 'answer'};
  }

  @override
  Future<void> setRemoteDescription(Map<String, dynamic> sdp) async {
    remoteSdp = sdp;
    remoteDescriptionApplied = true;
  }

  @override
  Future<void> addCandidate(Map<String, dynamic> candidate) async {
    candidates.add(candidate);
  }

  @override
  Future<void> setMicEnabled(bool enabled) async {
    micEnabled = enabled;
  }

  @override
  Future<void> setCameraEnabled(bool enabled) async {
    cameraEnabled = enabled;
  }

  @override
  Future<void> switchCamera(String deviceId) async {}

  @override
  Future<List<RtcCameraDevice>> listCameras() async => const [];

  @override
  Future<void> dispose() async {
    disposeCalled = true;
    await _iceController.close();
    await _stateController.close();
    await _trackController.close();
  }
}

void main() {
  late StreamController<ChatWsEvent> events;
  late List<Map<String, dynamic>> sent;
  late CallService service;

  setUp(() {
    CallService.resetForTesting();
    events = StreamController<ChatWsEvent>.broadcast();
    sent = [];
    service = CallService.instance;
    service.configureForTesting(
      sender: (packet) {
        sent.add(packet);
        return true;
      },
      peerFactory: FakeRtcPeer.create,
      eventStream: events.stream,
      iceServersFetcher: () async => null,
    );
  });

  tearDown(() {
    CallService.resetForTesting();
  });

  ChatWsEvent callEvent(String type, Map<String, dynamic> notification) =>
      ChatWsEvent(type: type, notification: notification);

  test('startCall sends call.invite and enters outgoing', () async {
    final ok = await service.startCall(42);
    expect(ok, isTrue);
    expect(service.state, RtcCallState.outgoing);
    expect(service.peerUid, 42);
    final invite = sent.single;
    expect(invite['type'], 'call.invite');
    expect(invite['target_uid'], 42);
    expect(invite['call_id'], isNotEmpty);
    expect((invite['payload'] as Map)['sdp'], 'fake-offer-sdp');
  });

  test('passes server ICE servers to the peer factory', () async {
    List<Map<String, dynamic>>? received;
    service.configureForTesting(
      iceServersFetcher: () async => [
        {
          'urls': ['turn:turn.example.com:3478'],
          'username': 'user',
          'credential': 'secret',
        },
      ],
      peerFactory: ({required videoEnabled, iceServers}) async {
        received = iceServers;
        return FakeRtcPeer();
      },
    );

    expect(await service.startCall(42), isTrue);
    expect(received, isNotNull);
    expect(received!.single['urls'], ['turn:turn.example.com:3478']);
  });

  test('startCall rejected when already in a call', () async {
    await service.startCall(42);
    final ok = await service.startCall(7);
    expect(ok, isFalse);
    expect(sent.length, 1);
  });

  test('incoming invite enters the incoming state and accept sends answer', () async {
      events.add(
        callEvent('call.invite', {
          'call_id': 'c1',
          'from_uid': 42,
          'payload': {'sdp': 'remote-sdp', 'sdp_type': 'offer'},
        }),
      );
      await Future<void>.delayed(Duration.zero);
      expect(service.state, RtcCallState.incoming);
      expect(service.peerUid, 42);

      final accepted = await service.acceptCall();
      expect(accepted, isTrue);
      expect(service.state, RtcCallState.connecting);
      final answer = sent.single;
      expect(answer['type'], 'call.answer');
      expect(answer['call_id'], 'c1');
      expect((answer['payload'] as Map)['sdp'], 'fake-answer-sdp');
    },
  );

  test('peer retry after a finished call is not rejected as busy', () async {
    events.add(
      callEvent('call.invite', {
        'call_id': 'c1',
        'from_uid': 42,
        'payload': {'sdp': 'offer-1', 'sdp_type': 'offer'},
      }),
    );
    await Future<void>.delayed(Duration.zero);
    events.add(
      callEvent('call.hangup', {
        'call_id': 'c1',
        'from_uid': 42,
        'reason': 'cancel',
      }),
    );
    await Future<void>.delayed(Duration.zero);
    expect(service.state, RtcCallState.ended);

    events.add(
      callEvent('call.invite', {
        'call_id': 'c2',
        'from_uid': 42,
        'payload': {'sdp': 'offer-2', 'sdp_type': 'offer'},
      }),
    );
    await Future<void>.delayed(Duration.zero);

    expect(sent.where((p) => p['type'] == 'call.hangup'), isEmpty);
    expect(service.state, RtcCallState.incoming);
    expect(service.callId, 'c2');
  });

  test('invite while a call is connected is still rejected as busy', () async {
    await service.startCall(42);
    final callId = sent.single['call_id'];
    events.add(
      callEvent('call.answer', {
        'call_id': callId,
        'from_uid': 42,
        'payload': {'sdp': 'remote-answer', 'sdp_type': 'answer'},
      }),
    );
    await Future<void>.delayed(Duration.zero);
    (service.debugPeer as FakeRtcPeer).emitIceState('connected');
    await Future<void>.delayed(Duration.zero);
    expect(service.state, RtcCallState.connected);

    events.add(
      callEvent('call.invite', {
        'call_id': 'other',
        'from_uid': 7,
        'payload': {'sdp': 'x', 'sdp_type': 'offer'},
      }),
    );
    await Future<void>.delayed(Duration.zero);

    final hangup = sent.lastWhere((p) => p['type'] == 'call.hangup');
    expect(hangup['reason'], 'busy');
    expect(service.state, RtcCallState.connected);
  });

  test('incoming invite while busy is auto-declined', () async {
    await service.startCall(1);
    events.add(
      callEvent('call.invite', {
        'call_id': 'other',
        'from_uid': 42,
        'payload': {'sdp': 'x', 'sdp_type': 'offer'},
      }),
    );
    await Future<void>.delayed(Duration.zero);
    final hangup = sent.lastWhere((p) => p['type'] == 'call.hangup');
    expect(hangup['reason'], 'busy');
    expect(hangup['target_uid'], 42);
    expect(service.state, RtcCallState.outgoing);
  });

  test(
    'peer retry while still ringing replaces the stale incoming call',
    () async {
      events.add(
        callEvent('call.invite', {
          'call_id': 'c1',
          'from_uid': 42,
          'payload': {'sdp': 'offer-1', 'sdp_type': 'offer'},
        }),
      );
      await Future<void>.delayed(Duration.zero);
      expect(service.callId, 'c1');

      events.add(
        callEvent('call.invite', {
          'call_id': 'c2',
          'from_uid': 42,
          'payload': {'sdp': 'offer-2', 'sdp_type': 'offer'},
        }),
      );
      await Future<void>.delayed(Duration.zero);

      expect(sent.where((p) => p['type'] == 'call.hangup'), isEmpty);
      expect(service.state, RtcCallState.incoming);
      expect(service.callId, 'c2');
      expect(service.peerUid, 42);

      expect(await service.acceptCall(), isTrue);
      final answer = sent.last;
      expect(answer['type'], 'call.answer');
      expect(answer['call_id'], 'c2');
      expect((answer['payload'] as Map)['sdp'], 'fake-answer-sdp');
    },
  );

  test(
    'incoming invite from another peer while ringing is declined as busy',
    () async {
      events.add(
        callEvent('call.invite', {
          'call_id': 'c1',
          'from_uid': 42,
          'payload': {'sdp': 'offer-1', 'sdp_type': 'offer'},
        }),
      );
      await Future<void>.delayed(Duration.zero);

      events.add(
        callEvent('call.invite', {
          'call_id': 'c9',
          'from_uid': 7,
          'payload': {'sdp': 'offer-9', 'sdp_type': 'offer'},
        }),
      );
      await Future<void>.delayed(Duration.zero);

      final hangup = sent.lastWhere((p) => p['type'] == 'call.hangup');
      expect(hangup['reason'], 'busy');
      expect(hangup['target_uid'], 7);
      expect(service.callId, 'c1');
      expect(service.state, RtcCallState.incoming);
    },
  );

  test(
    'unanswered incoming call ends itself and stops blocking new calls',
    () async {
      service.configureForTesting(
        incomingRingTimeout: const Duration(milliseconds: 20),
      );
      events.add(
        callEvent('call.invite', {
          'call_id': 'c1',
          'from_uid': 42,
          'payload': {'sdp': 'offer-1', 'sdp_type': 'offer'},
        }),
      );
      await Future<void>.delayed(Duration.zero);
      expect(service.state, RtcCallState.incoming);

      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(service.state, RtcCallState.ended);
      expect(service.endReason, RtcCallEndReason.cancelled);
      final hangup = sent.lastWhere((p) => p['type'] == 'call.hangup');
      expect(hangup['call_id'], 'c1');
      expect(hangup['reason'], 'cancel');

      events.add(
        callEvent('call.invite', {
          'call_id': 'c2',
          'from_uid': 7,
          'payload': {'sdp': 'offer-2', 'sdp_type': 'offer'},
        }),
      );
      await Future<void>.delayed(Duration.zero);
      expect(service.state, RtcCallState.incoming);
      expect(service.peerUid, 7);
    },
  );

  test('accepting an incoming call cancels the ring timeout', () async {
    service.configureForTesting(
      incomingRingTimeout: const Duration(milliseconds: 20),
    );
    events.add(
      callEvent('call.invite', {
        'call_id': 'c1',
        'from_uid': 42,
        'payload': {'sdp': 'offer-1', 'sdp_type': 'offer'},
      }),
    );
    await Future<void>.delayed(Duration.zero);
    expect(await service.acceptCall(), isTrue);

    await Future<void>.delayed(const Duration(milliseconds: 80));

    expect(service.state, RtcCallState.connecting);
  });

  test('call.ice buffered before answer then flushed to peer', () async {
    events.add(
      callEvent('call.invite', {
        'call_id': 'c1',
        'from_uid': 42,
        'payload': {'sdp': 'remote-sdp', 'sdp_type': 'offer'},
      }),
    );
    events.add(
      callEvent('call.ice', {
        'call_id': 'c1',
        'from_uid': 42,
        'candidate': {'candidate': 'a=b', 'sdpMid': '0', 'sdpMLineIndex': 0},
      }),
    );
    await Future<void>.delayed(Duration.zero);
    await service.acceptCall();
    final servicePeer = service.debugPeer as FakeRtcPeer;
    expect(servicePeer.remoteDescriptionApplied, isTrue);
    expect(servicePeer.candidates.single['candidate'], 'a=b');
  });

  test('decline sends call.hangup decline and ends call', () async {
    events.add(
      callEvent('call.invite', {
        'call_id': 'c1',
        'from_uid': 42,
        'payload': {'sdp': 'remote-sdp', 'sdp_type': 'offer'},
      }),
    );
    await Future<void>.delayed(Duration.zero);
    service.declineCall();
    expect(service.state, RtcCallState.ended);
    final hangup = sent.single;
    expect(hangup['type'], 'call.hangup');
    expect(hangup['reason'], 'decline');
  });

  test('call.ack offline fails the outgoing call', () async {
    await service.startCall(42);
    final callId = sent.single['call_id'];
    events.add(
      callEvent('call.ack', {
        'call_id': callId,
        'for': 'call.invite',
        'status': 'offline',
      }),
    );
    await Future<void>.delayed(Duration.zero);
    expect(service.state, RtcCallState.failed);
    expect(service.endReason, RtcCallEndReason.offline);
  });

  test('call.ack not_friends fails the outgoing call', () async {
    await service.startCall(42);
    final callId = sent.single['call_id'];
    events.add(
      callEvent('call.ack', {
        'call_id': callId,
        'for': 'call.invite',
        'status': 'not_friends',
      }),
    );
    await Future<void>.delayed(Duration.zero);
    expect(service.state, RtcCallState.failed);
    expect(service.endReason, RtcCallEndReason.notFriends);
  });

  test('answer leads to connecting then connected on ICE state', () async {
    await service.startCall(42);
    final callId = sent.single['call_id'];
    events.add(
      callEvent('call.answer', {
        'call_id': callId,
        'from_uid': 42,
        'payload': {'sdp': 'remote-answer', 'sdp_type': 'answer'},
      }),
    );
    await Future<void>.delayed(Duration.zero);
    expect(service.state, RtcCallState.connecting);
    final peer = service.debugPeer as FakeRtcPeer;
    peer.emitIceState('connected');
    await Future<void>.delayed(Duration.zero);
    expect(service.state, RtcCallState.connected);
  });

  test('remote hangup cancel finishes the call', () async {
    await service.startCall(42);
    final callId = sent.single['call_id'];
    events.add(
      callEvent('call.hangup', {
        'call_id': callId,
        'from_uid': 42,
        'reason': 'cancel',
      }),
    );
    await Future<void>.delayed(Duration.zero);
    expect(service.state, RtcCallState.ended);
    expect(service.endReason, RtcCallEndReason.cancelled);
  });

  test(
    'retry after ring timeout starts a fresh call with a new call id',
    () async {
      service.configureForTesting(
        ringTimeout: const Duration(milliseconds: 20),
      );
      expect(await service.startCall(42), isTrue);
      final firstId = sent.single['call_id'];

      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(service.state, RtcCallState.failed);
      expect(service.endReason, RtcCallEndReason.noAnswer);

      expect(await service.retryCall(), isTrue);
      expect(service.state, RtcCallState.outgoing);
      final retried = sent.last;
      expect(retried['type'], 'call.invite');
      expect(retried['target_uid'], 42);
      expect(retried['call_id'], isNot(firstId));
    },
  );

  test('hangup sends cancel while outgoing', () async {
    await service.startCall(42);
    service.hangup();
    final hangup = sent.last;
    expect(hangup['type'], 'call.hangup');
    expect(hangup['reason'], 'cancel');
    expect(service.state, RtcCallState.ended);
  });

  test('toggleMute and toggleCamera flip flags and delegate to peer', () async {
    await service.startCall(1);
    final peer = service.debugPeer as FakeRtcPeer;
    await service.toggleMute();
    expect(service.micEnabled, isFalse);
    expect(peer.micEnabled, isFalse);
    await service.toggleMute();
    expect(service.micEnabled, isTrue);
    expect(peer.micEnabled, isTrue);
    await service.toggleCamera();
    expect(service.cameraEnabled, isFalse);
    expect(peer.cameraEnabled, isFalse);
  });

  testWidgets('an incoming invite shows the invite sheet, not the call panel', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: Stack(children: [IncomingCallOverlay()]),
        ),
      ),
    );

    events.add(
      callEvent('call.invite', {
        'call_id': 'c-sheet',
        'from_uid': 42,
        'payload': {'sdp': 'remote-sdp', 'sdp_type': 'offer'},
      }),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // 接听前只有邀请弹层：两个动作都在，且没有"通话中"的控件。
    expect(find.text('忽略'), findsOneWidget);
    expect(find.text('接听'), findsOneWidget);

    await tester.tap(find.text('接听'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // 接听后弹层消失、进入 connecting。
    expect(find.text('忽略'), findsNothing);
    expect(service.state, RtcCallState.connecting);

    // 接听会挂上 20s 的连接超时定时器；pending timer 的检查发生在 tearDown
    // 之前，所以必须在测试体内主动收尾。
    CallService.resetForTesting();
  });
}
