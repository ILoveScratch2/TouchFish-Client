import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:touchfish_client/models/message_model.dart';
import 'package:touchfish_client/services/api/tf_api_client.dart';
import 'package:touchfish_client/services/message_sync_service.dart';

void main() {
  group('MessageSyncService sequence gap detection', () {
    test('observing messages advances the latest sequence', () {
      final service = MessageSyncService.instance;
      service.clear();

      service.observeMessage(
        'U1',
        ChatMessage(
          id: '1',
          mid: 1,
          text: 'a',
          timestamp: DateTime.now(),
          isMe: false,
          roomSeq: 5,
        ),
      );
      expect(service.lastSeqOf('U1'), 5);

      service.observeMessage(
        'U1',
        ChatMessage(
          id: '2',
          mid: 2,
          text: 'b',
          timestamp: DateTime.now(),
          isMe: false,
          roomSeq: 6,
        ),
      );
      expect(service.lastSeqOf('U1'), 6);
    });

    test('out-of-order messages do not regress the sequence', () {
      final service = MessageSyncService.instance;
      service.clear();

      service.registerRoomSeq('G5', 10);
      service.observeMessage(
        'G5',
        ChatMessage(
          id: 'old',
          mid: 9,
          text: 'stale',
          timestamp: DateTime.now(),
          isMe: false,
          roomSeq: 8,
        ),
      );
      expect(service.lastSeqOf('G5'), 10);
    });

    test('registerRoomSeq only ever advances', () {
      final service = MessageSyncService.instance;
      service.clear();
      service.registerRoomSeq('U2', 3);
      service.registerRoomSeq('U2', 1);
      expect(service.lastSeqOf('U2'), 3);
    });

    test('oversized gap falls back to incremental sync instead of enumerating',
        () async {
      final cursors = <int>[];
      final service = MessageSyncService.forTesting(
        fetchMessages: (request) async {
          cursors.add(request.lastSeq);
          return (
            messages: <ChatMessage>[],
            currentSeq: 520,
            hasMore: false,
          );
        },
        processMessages: (_, _) {},
        saveSyncPoint: (_, _) async {},
      );
      service.registerRoomSeq('U9', 10);
      service.registerRoomSeq('U9', 520, recordGaps: true);
      await pumpEventQueue();

      expect(service.queuedMissingForTesting('U9'), isEmpty,
          reason: 'gap too large for enumeration');
      expect(cursors, isNotEmpty, reason: 'fetchMessages should be called for incremental sync');
      expect(cursors.first, 10, reason: 'incremental sync should start from the last known sequence');
    });

    test('observeMessage shares the same threshold and fallback', () async {
      final cursors = <int>[];
      final service = MessageSyncService.forTesting(
        fetchMessages: (request) async {
          cursors.add(request.lastSeq);
          return (messages: <ChatMessage>[], currentSeq: 900, hasMore: false);
        },
        processMessages: (_, _) {},
        saveSyncPoint: (_, _) async {},
      );
      service.registerRoomSeq('U12', 10);
      service.observeMessage('U12', _messageWithSeq(900));
      await pumpEventQueue();

      expect(service.queuedMissingForTesting('U12'), isEmpty,
          reason: 'even the only enumeration path online must have an upper limit');
      expect(cursors, isNotEmpty, reason: 'a large gap should trigger incremental sync instead of enumeration');
      expect(service.lastSeqOf('U12'), 900);
    });

    test('rate limit stops resync loop and defers remaining rooms', () async {
      final calls = <String>[];
      final service = MessageSyncService.forTesting(
        fetchMessages: (request) async {
          calls.add(request.roomId);
          throw const TfRateLimitException(retryAfterSeconds: 30);
        },
        processMessages: (_, _) {},
        saveSyncPoint: (_, _) async {},
      );
      addTearDown(service.clear);

      service.registerRoomSeq('U1', 1);
      service.registerRoomSeq('U2', 1);
      await service.resyncAfterReconnect(['U1', 'U2']);

      expect(calls, ['U1'], reason: '429 still forking wyf? no u should not do that!!');
      expect(service.isRateLimited, isTrue);
    });

    test('oversized gap does not advance cursor while a sync is in flight',
        () async {
      final gate = Completer<void>();
      final service = MessageSyncService.forTesting(
        fetchMessages: (request) async {
          await gate.future;
          return (messages: <ChatMessage>[], currentSeq: 10, hasMore: false);
        },
        processMessages: (_, _) {},
        saveSyncPoint: (_, _) async {},
      );
      service.registerRoomSeq('U13', 10);
      final inflight = service.syncRoomIncrementalForTesting('U13');
      service.registerRoomSeq('U13', 900, recordGaps: true);

      expect(service.lastSeqOf('U13'), 10,
          reason: 'if the cursor is advanced while a sync is in flight, the gap could be permanently skipped');

      gate.complete();
      await inflight;
    });
  });

  group('missing sequence range compression', () {
    test('compresses consecutive sequences into ranges', () {
      final result = MessageSyncService.compressMissingRanges([
        1,
        2,
        3,
        5,
        7,
        8,
      ]);
      expect(result.singles, [5]);
      expect(result.ranges, [
        {'start_seq': 1, 'end_seq': 3},
        {'start_seq': 7, 'end_seq': 8},
      ]);
    });

    test('all-single and all-range inputs', () {
      final singles = MessageSyncService.compressMissingRanges([4, 9]);
      expect(singles.singles, [4, 9]);
      expect(singles.ranges, isEmpty);

      final ranges = MessageSyncService.compressMissingRanges([1, 2, 3]);
      expect(ranges.singles, isEmpty);
      expect(ranges.ranges, [
        {'start_seq': 1, 'end_seq': 3},
      ]);
    });
  });

  group('message sync pagination and retry', () {
    test('uses the batch max roomSeq and consumes hasMore', () async {
      final cursors = <int>[];
      final processed = <int>[];
      int? savedSeq;
      var call = 0;
      final service = MessageSyncService.forTesting(
        fetchMessages: (request) async {
          cursors.add(request.lastSeq);
          call++;
          if (call == 1) {
            return (
              messages: [_messageWithSeq(11), _messageWithSeq(12)],
              currentSeq: 50,
              hasMore: true,
            );
          }
          return (
            messages: [_messageWithSeq(13)],
            currentSeq: 50,
            hasMore: false,
          );
        },
        processMessages: (_, messages) {
          processed.addAll(messages.map((message) => message.roomSeq!));
        },
        saveSyncPoint: (_, seq) async => savedSeq = seq,
      );
      service.registerRoomSeq('U1', 10);

      await service.syncRoomIncrementalForTesting('U1');

      expect(cursors, [10, 12]);
      expect(processed, [11, 12, 13]);
      expect(service.lastSeqOf('U1'), 13);
      expect(savedSeq, 13);
    });

    test('lastMid migration consumes every page', () async {
      final requests = <MessageSyncRequest>[];
      var call = 0;
      final service = MessageSyncService.forTesting(
        fetchMessages: (request) async {
          requests.add(request);
          call++;
          return call == 1
              ? (messages: [_messageWithSeq(21)], currentSeq: 30, hasMore: true)
              : (
                  messages: [_messageWithSeq(22)],
                  currentSeq: 30,
                  hasMore: false,
                );
        },
        processMessages: (_, _) {},
        saveSyncPoint: (_, _) async {},
      );

      await service.syncRoomFromMid('G2', 200);

      expect(requests, hasLength(2));
      expect(requests.first.lastMid, 200);
      expect(requests.first.lastSeq, 0);
      expect(requests.last.lastMid, isNull);
      expect(requests.last.lastSeq, 21);
      expect(service.lastSeqOf('G2'), 22);
    });

    test('failed gap sync keeps missing sequences for retry', () async {
      var shouldFail = true;
      final service = MessageSyncService.forTesting(
        fetchMessages: (_) async {
          if (shouldFail) throw StateError('network failed');
          return (
            messages: [_messageWithSeq(2), _messageWithSeq(3)],
            currentSeq: 3,
            hasMore: false,
          );
        },
        processMessages: (_, _) {},
      );
      addTearDown(service.clear);
      service.queueMissingForTesting('U3', [2, 3]);

      await service.syncMissingForTesting('U3');
      expect(service.queuedMissingForTesting('U3'), {2, 3});

      shouldFail = false;
      await service.syncMissingForTesting('U3');
      expect(service.queuedMissingForTesting('U3'), isEmpty);
    });

    test('backoff resets once the gap queue drains', () async {
      var shouldFail = true;
      final service = MessageSyncService.forTesting(
        fetchMessages: (_) async {
          if (shouldFail) throw StateError('network failed');
          return (
            messages: [_messageWithSeq(2)],
            currentSeq: 2,
            hasMore: false,
          );
        },
        processMessages: (_, _) {},
      );
      addTearDown(service.clear);
      service.queueMissingForTesting('R1', [2]);

      await service.syncMissingForTesting('R1');
      expect(service.retryAttemptsForTesting('R1'), 1);

      shouldFail = false;
      await service.syncMissingForTesting('R1');
      expect(service.queuedMissingForTesting('R1'), isEmpty);
      // 上一轮的重试定时器还挂着，但不能因此认为「本轮又排了重试」
      expect(service.retryAttemptsForTesting('R1'), 0);
    });

    test('large gaps are split into bounded requests', () async {
      final requestSizes = <int>[];
      final service = MessageSyncService.forTesting(
        fetchMessages: (request) async {
          final sequences = <int>[...request.missingSequences];
          for (final range in request.missingSequenceRanges) {
            sequences.addAll(
              List<int>.generate(
                range['end_seq']! - range['start_seq']! + 1,
                (index) => range['start_seq']! + index,
              ),
            );
          }
          requestSizes.add(sequences.length);
          return (
            messages: sequences.map(_messageWithSeq).toList(),
            currentSeq: 251,
            hasMore: false,
          );
        },
        processMessages: (_, _) {},
      );
      addTearDown(service.clear);
      service.queueMissingForTesting(
        'U4',
        List<int>.generate(250, (i) => i + 1),
      );

      await service.syncMissingForTesting('U4');

      expect(requestSizes, [100, 100, 50]);
      expect(service.queuedMissingForTesting('U4'), isEmpty);
    });
  });

  group('recalled message phantom seq handling', () {
    test('forgotten seqs are removed from the queue and never requested', () async {
      final requested = <int>[];
      final service = MessageSyncService.forTesting(
        fetchMessages: (request) async {
          requested.addAll(request.missingSequences);
          return (
            messages: request.missingSequences.map(_messageWithSeq).toList(),
            currentSeq: 3,
            hasMore: false,
          );
        },
        processMessages: (_, _) {},
      );
      addTearDown(service.clear);
      service.queueMissingForTesting('U7', [2, 3]);
      service.forgetMissingSeq('U7', 2);

      await service.syncMissingForTesting('U7');

      expect(requested, [3]);
      expect(service.queuedMissingForTesting('U7'), isEmpty);
    });

    test('observeMessage does not re-queue a forgotten seq', () async {
      final gate = Completer<void>();
      final requests = <MessageSyncRequest>[];
      final service = MessageSyncService.forTesting(
        fetchMessages: (request) async {
          requests.add(request);
          await gate.future;
          return (
            messages: [_messageWithSeq(3)],
            currentSeq: 3,
            hasMore: false,
          );
        },
        processMessages: (_, _) {},
      );
      addTearDown(() {
        gate.complete();
        service.clear();
      });
      service.registerRoomSeq('U5', 1);
      service.forgetMissingSeq('U5', 2);

      service.observeMessage('U5', _messageWithSeq(4));
      await Future<void>.delayed(Duration.zero);

      expect(requests.single.missingSequences, [3]);
      expect(requests.single.missingSequenceRanges, isEmpty);
    });

    test('forget during in-flight batch drops the seq instead of re-queueing',
        () async {
      final gate = Completer<void>();
      final service = MessageSyncService.forTesting(
        fetchMessages: (_) async {
          await gate.future;
          return (
            messages: [_messageWithSeq(3)],
            currentSeq: 3,
            hasMore: false,
          );
        },
        processMessages: (_, _) {},
      );
      addTearDown(service.clear);
      service.queueMissingForTesting('U6', [2, 3]);

      final syncFuture = service.syncMissingForTesting('U6');
      service.forgetMissingSeq('U6', 2);
      gate.complete();
      await syncFuture;

      expect(service.queuedMissingForTesting('U6'), isEmpty);
    });
  });

  group('current_seq permanent-gap drop rule', () {
    test('seqs below currentSeq that are not returned are dropped', () async {
      final service = MessageSyncService.forTesting(
        fetchMessages: (_) async {
          return (
            messages: [_messageWithSeq(3)],
            currentSeq: 9,
            hasMore: false,
          );
        },
        processMessages: (_, _) {},
      );
      addTearDown(service.clear);
      service.queueMissingForTesting('U8', [2, 3]);

      await service.syncMissingForTesting('U8');

      expect(service.queuedMissingForTesting('U8'), isEmpty);
    });

    test('empty response with higher currentSeq drops all queued seqs',
        () async {
      final service = MessageSyncService.forTesting(
        fetchMessages: (_) async {
          return (messages: <ChatMessage>[], currentSeq: 9, hasMore: false);
        },
        processMessages: (_, _) {},
      );
      addTearDown(service.clear);
      service.queueMissingForTesting('U9', [5]);

      await service.syncMissingForTesting('U9');

      expect(service.queuedMissingForTesting('U9'), isEmpty);
    });

    test('dropped seqs are not re-queued by later observeMessage', () async {
      var call = 0;
      final requests = <MessageSyncRequest>[];
      final gate = Completer<void>();
      final service = MessageSyncService.forTesting(
        fetchMessages: (request) async {
          call++;
          if (call == 1) {
            return (messages: <ChatMessage>[], currentSeq: 9, hasMore: false);
          }
          requests.add(request);
          await gate.future;
          return (messages: <ChatMessage>[], currentSeq: 12, hasMore: false);
        },
        processMessages: (_, _) {},
      );
      addTearDown(() {
        gate.complete();
        service.clear();
      });
      service.registerRoomSeq('U10', 4);
      service.queueMissingForTesting('U10', [5]);

      await service.syncMissingForTesting('U10');
      expect(service.queuedMissingForTesting('U10'), isEmpty);

      service.observeMessage('U10', _messageWithSeq(12));
      await Future<void>.delayed(Duration.zero);

      expect(requests, hasLength(1));
      expect(requests.single.missingSequences, isEmpty);
      expect(requests.single.missingSequenceRanges, [
        {'start_seq': 6, 'end_seq': 11},
      ]);
    });

    test('seqs at or above currentSeq are kept (fallback safety)', () async {
      final service = MessageSyncService.forTesting(
        fetchMessages: (_) async {
          return (messages: <ChatMessage>[], currentSeq: 1, hasMore: false);
        },
        processMessages: (_, _) {},
      );
      addTearDown(service.clear);
      service.registerRoomSeq('U11', 1);
      service.queueMissingForTesting('U11', [2]);

      await service.syncMissingForTesting('U11');

      expect(service.queuedMissingForTesting('U11'), {2});
    });
  });

  group('ChatMessage.fromServerMessage', () {
    test('parses a plain message with room_seq', () {
      final message = ChatMessage.fromServerMessage({
        'event': 'message.plain',
        'title': '1700000000.0',
        'content': 'hello',
        'sender': 'U42',
        'mid': 7,
        'client_mid': 'cm-1',
        'room_id': 'U42',
        'room_seq': 12,
        'mentioned_uids': [1],
        'mentions_me': true,
        'should_alert': true,
      }, myUid: 1);

      expect(message.mid, 7);
      expect(message.senderUid, 42);
      expect(message.isMe, isFalse);
      expect(message.text, 'hello');
      expect(message.roomSeq, 12);
      expect(message.mentionedUids, [1]);
      expect(message.mentionsMe, isTrue);
      expect(message.shouldAlert, isTrue);
      expect(message.type, MessageType.text);
    });

    test('parses a group file message', () {
      final message = ChatMessage.fromServerMessage({
        'event': 'message.file',
        'title': '1700000000.0',
        'content':
            'a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2',
        'sender': 'G5U42',
        'mid': 8,
        'file_hash':
            'a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2',
        'room_id': 'G5',
        'group_id': 5,
        'room_seq': 13,
        'file': {
          'file_name': 'photo.png',
          'size': 100,
          'mime_type': 'image/png',
        },
        'mentioned_uids': <int>[],
        'mentions_me': false,
        'should_alert': false,
      }, myUid: 1);

      expect(message.mid, 8);
      expect(message.senderUid, 42);
      expect(message.roomSeq, 13);
      expect(message.type, MessageType.image);
      expect(message.media?.fileName, 'photo.png');
    });

    test('parses a recalled tombstone', () {
      final message = ChatMessage.fromServerMessage({
        'event': 'message.plain',
        'title': '1700000000.0',
        'content': null,
        'sender': 'U42',
        'mid': 7,
        'room_id': 'U42',
        'room_seq': 14,
        'deleted': true,
        'deleted_at': 1700000100.0,
        'deleted_by': 42,
      }, myUid: 1);

      expect(message.isDeleted, isTrue);
      expect(message.roomSeq, 14);
      expect(message.deletedBy, 42);
    });

    test('detects own messages via myUid', () {
      final message = ChatMessage.fromServerMessage({
        'event': 'message.plain',
        'title': '1700000000.0',
        'content': 'self',
        'sender': 'U1',
        'mid': 9,
        'room_id': 'U1',
        'room_seq': 1,
      }, myUid: 1);
      expect(message.isMe, isTrue);
    });
  });

  group('ChatMessage.fromMessageRecord with room_seq', () {
    test('sync records carry room_seq', () {
      final message = ChatMessage.fromMessageRecord({
        'mid': 7,
        'sender_uid': 2,
        'content': 'synced',
        'content_type': 'plain',
        'send_time': 1700000000.0,
        'room_seq': 12,
        'deleted': 0,
      }, 1);

      expect(message.mid, 7);
      expect(message.senderUid, 2);
      expect(message.text, 'synced');
      expect(message.roomSeq, 12);
      expect(message.isMe, isFalse);
    });

    test('deleted tombstone keeps room_seq', () {
      final message = ChatMessage.fromMessageRecord({
        'mid': 7,
        'sender_uid': 2,
        'content': null,
        'content_type': 'plain',
        'send_time': 1700000000.0,
        'room_seq': 15,
        'deleted': 1,
        'deleted_at': 1700000100.0,
        'deleted_by': 2,
      }, 1);

      expect(message.isDeleted, isTrue);
      expect(message.roomSeq, 15);
      expect(message.deletedBy, 2);
    });

    test('file records infer image/video/audio/file type from mime', () {
      final image = ChatMessage.fromMessageRecord({
        'mid': 10,
        'sender_uid': 2,
        'content':
            'a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2',
        'content_type': 'file',
        'file_hash':
            'a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2',
        'send_time': 1700000000.0,
        'room_seq': 20,
        'deleted': 0,
        'file_metadata': {'file_name': 'photo.png', 'mime_type': 'image/png'},
      }, 1);
      expect(image.type, MessageType.image);
      expect(image.media?.mimeType, 'image/png');

      final video = ChatMessage.fromMessageRecord({
        'mid': 11,
        'sender_uid': 2,
        'content': 'v1',
        'content_type': 'file',
        'file_hash': 'v1',
        'send_time': 1700000000.0,
        'room_seq': 21,
        'deleted': 0,
        'file': {'file_name': 'clip.mp4', 'mime_type': 'video/mp4'},
      }, 1);
      expect(video.type, MessageType.video);

      final audio = ChatMessage.fromMessageRecord({
        'mid': 12,
        'sender_uid': 2,
        'content': 'a1',
        'content_type': 'file',
        'file_hash': 'a1',
        'send_time': 1700000000.0,
        'room_seq': 22,
        'deleted': 0,
        'file_metadata': {'file_name': 'voice.mp3', 'mime_type': 'audio/mpeg'},
      }, 1);
      expect(audio.type, MessageType.audio);

      final plain = ChatMessage.fromMessageRecord({
        'mid': 13,
        'sender_uid': 2,
        'content': 'd1',
        'content_type': 'file',
        'file_hash': 'd1',
        'send_time': 1700000000.0,
        'room_seq': 23,
        'deleted': 0,
        'file_metadata': {
          'file_name': 'doc.zip',
          'mime_type': 'application/zip',
        },
      }, 1);
      expect(plain.type, MessageType.file);

      final unknown = ChatMessage.fromMessageRecord({
        'mid': 14,
        'sender_uid': 2,
        'content': 'u1',
        'content_type': 'file',
        'file_hash': 'u1',
        'send_time': 1700000000.0,
        'room_seq': 24,
        'deleted': 0,
      }, 1);
      expect(unknown.type, MessageType.file);
    });

    test('voice records without mime_type stay audio (m4a regression)', () {
      final voice = ChatMessage.fromMessageRecord({
        'mid': 16,
        'sender_uid': 2,
        'content': 'h1',
        'content_type': 'file',
        'file_hash': 'h1',
        'send_time': 1700000000.0,
        'room_seq': 26,
        'deleted': 0,
        'duration': 3200,
        'file': {
          'file_name': 'voice_1795349646494.m4a',
          'filename': 'voice_1795349646494.m4a',
          'file_type': 'm4a',
          'extension': '.m4a',
          'size': 19968,
        },
      }, 1);

      expect(voice.type, MessageType.audio);
      expect(voice.media?.mimeType, 'audio/mp4');
      expect(voice.media?.durationMs, 3200);
      final voiceByExtension = ChatMessage.fromMessageRecord({
        'mid': 17,
        'sender_uid': 2,
        'content': 'h2',
        'content_type': 'file',
        'file_hash': 'h2',
        'send_time': 1700000000.0,
        'room_seq': 27,
        'deleted': 0,
        'file': {'file_name': 'voice_2', 'extension': '.m4a'},
      }, 1);
      expect(voiceByExtension.type, MessageType.audio);
    });
  });

  group('adoptServerBaseline', () {
    test('uses the server seq without any network round trip', () async {
      var fetchCalls = 0;
      int? savedSeq;
      final service = MessageSyncService.forTesting(
        fetchMessages: (_) async {
          fetchCalls++;
          return (
            messages: const <ChatMessage>[],
            currentSeq: 0,
            hasMore: false,
          );
        },
        processMessages: (_, _) {},
        saveSyncPoint: (_, seq) async => savedSeq = seq,
      );
      addTearDown(service.clear);

      await service.adoptServerBaseline('U1', 42);

      expect(service.lastSeqOf('U1'), 42);
      expect(savedSeq, 42);
      expect(fetchCalls, 0);
    });

    test('rejects invalid seq and never regresses an existing baseline',
        () async {
      final saved = <int>[];
      final service = MessageSyncService.forTesting(
        fetchMessages: (_) async => (
          messages: const <ChatMessage>[],
          currentSeq: 0,
          hasMore: false,
        ),
        processMessages: (_, _) {},
        saveSyncPoint: (_, seq) async => saved.add(seq),
      );
      addTearDown(service.clear);

      await service.adoptServerBaseline('U1', 0);
      expect(service.lastSeqOf('U1'), isNull);

      service.registerRoomSeq('U1', 10);
      await service.adoptServerBaseline('U1', 42);
      expect(service.lastSeqOf('U1'), 10);
      expect(saved, isEmpty);
    });

    test('seq space jump adopts current baseline instead of full paging',
        () async {
      final requests = <MessageSyncRequest>[];
      final saved = <int>[];
      final renumbered = <(String, int)>[];
      final processed = <List<ChatMessage>>[];
      final service = MessageSyncService.forTesting(
        fetchMessages: (request) async {
          requests.add(request);
          return (
            messages: [
              _messageWithSeq(1000000001),
              _messageWithSeq(1000000002),
            ],
            currentSeq: 1000000500,
            hasMore: true,
          );
        },
        processMessages: (_, msgs) => processed.add(msgs),
        saveSyncPoint: (_, seq) async => saved.add(seq),
        onSeqRenumbered: (roomId, seq) async => renumbered.add((roomId, seq)),
      );
      addTearDown(service.clear);
      // 旧编号空间的小水位（如抬升/重排迁移前保存的同步点）
      service.registerRoomSeq('U9', 250);

      await service.resyncAfterReconnect(const ['U9']);

      expect(requests.length, 1, reason: '首包即识别跳变，不再逐页翻全房间');
      expect(saved.last, 1000000500);
      expect(service.lastSeqOf('U9'), 1000000500);
      expect(processed, isEmpty, reason: '旧编号页不进入缓存');
      expect(renumbered, [('U9', 1000000500)]);
    });
  });
}

ChatMessage _messageWithSeq(int seq) => ChatMessage(
  id: '$seq',
  mid: seq,
  text: 'message $seq',
  timestamp: DateTime.fromMillisecondsSinceEpoch(seq * 1000),
  isMe: false,
  roomSeq: seq,
);
