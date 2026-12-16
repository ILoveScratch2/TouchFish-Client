import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/message_model.dart';
import '../models/settings_service.dart';
import '../utils/talker.dart';
import 'api/tf_api_client.dart';
import 'auth_state.dart';
import 'chat_data_service.dart';
import 'local_message_store.dart';

class MessageSyncRequest {
  final int uid;
  final String password;
  final String roomId;
  final int lastSeq;
  final int? lastMid;
  final List<int> missingSequences;
  final List<Map<String, int>> missingSequenceRanges;
  final int limit;

  const MessageSyncRequest({
    required this.uid,
    required this.password,
    required this.roomId,
    this.lastSeq = 0,
    this.lastMid,
    this.missingSequences = const [],
    this.missingSequenceRanges = const [],
    this.limit = 100,
  });
}

typedef MessageSyncFetcher =
    Future<MessageSyncResult> Function(MessageSyncRequest request);

/// 消息增量同步服务
///
/// 补拉的消息静默合并，不然就会把wyf消息轰炸死
class MessageSyncService extends ChangeNotifier {
  MessageSyncService._({
    MessageSyncFetcher? fetchMessages,
    int? Function()? uidProvider,
    String? Function()? passwordProvider,
    void Function(String, List<ChatMessage>)? processMessages,
    Future<void> Function(String, int)? saveSyncPoint,
    Future<void> Function(String, int)? onSeqRenumbered,
    Duration pageDelay = _defaultBatchDelay,
    Duration retryDelay = const Duration(seconds: 3),
  }) : _fetchMessagesOverride = fetchMessages,
       _uidProvider = uidProvider ?? (() => AuthState.instance.uid),
       _passwordProvider =
           passwordProvider ?? (() => AuthState.instance.password),
       _processMessagesOverride = processMessages,
       _saveSyncPointOverride = saveSyncPoint,
       _onSeqRenumberedOverride = onSeqRenumbered,
       _pageDelay = pageDelay,
       _retryDelay = retryDelay;

  @visibleForTesting
  factory MessageSyncService.forTesting({
    required MessageSyncFetcher fetchMessages,
    int uid = 1,
    String password = 'password',
    void Function(String, List<ChatMessage>)? processMessages,
    Future<void> Function(String, int)? saveSyncPoint,
    Future<void> Function(String, int)? onSeqRenumbered,
    Duration pageDelay = Duration.zero,
    Duration retryDelay = const Duration(hours: 1),
  }) => MessageSyncService._(
    fetchMessages: fetchMessages,
    uidProvider: () => uid,
    passwordProvider: () => password,
    processMessages: processMessages,
    saveSyncPoint: saveSyncPoint,
    onSeqRenumbered: onSeqRenumbered ?? (_, _) async {},
    pageDelay: pageDelay,
    retryDelay: retryDelay,
  );

  static MessageSyncService? _instance;
  static MessageSyncService get instance =>
      _instance ??= MessageSyncService._();

  static const int _syncBatchSize = 100;
  static const Duration _defaultBatchDelay = Duration(milliseconds: 300);

  /// 首包 seq 相对游标的最大 ok 跳动
  static const int _seqJumpTolerance = 200;

  /// 缓冲的补拉消息达到该数量就先处理一批
  /// 避免整轮同步几千条
  static const int _pendingFlushThreshold = 500;

  final MessageSyncFetcher? _fetchMessagesOverride;
  final int? Function() _uidProvider;
  final String? Function() _passwordProvider;
  final void Function(String, List<ChatMessage>)? _processMessagesOverride;
  final Future<void> Function(String, int)? _saveSyncPointOverride;
  final Future<void> Function(String, int)? _onSeqRenumberedOverride;
  final Duration _pageDelay;
  final Duration _retryDelay;

  final Map<String, int> _latestSeq = {};
  final Set<String> _syncingRooms = {};
  final Map<String, Set<int>> _queuedMissing = {};
  final Map<String, Set<int>> _inFlightMissing = {};
  final Map<String, Set<int>> _forgottenMissing = {};
  final Map<String, Timer> _retryTimers = {};
  final Map<String, int> _retryAttempts = {};

  /// HTTP 429
  DateTime? _rateLimitedUntil;
  Timer? _rateLimitRetryTimer;
  final Set<String> _rateLimitPendingRooms = {};

  bool get isRateLimited {
    final until = _rateLimitedUntil;
    return until != null && DateTime.now().isBefore(until);
  }

  static const int _maxRetryAttempts = 8;
  static const Duration _maxRetryDelay = Duration(minutes: 5);

  // 同步进度状态
  final Map<String, int> _activeSyncs = {};
  final Map<String, int> _visibleSyncs = {};
  final Map<String, int> _syncedCount = {};
  final Map<String, int> _batchRound = {};
  final Map<String, DateTime> _completedAt = {};
  final Map<String, Timer> _phaseTimers = {};

  /// 同步会话进行中缓冲的补拉消息
  final Map<String, List<ChatMessage>> _pendingSynced = {};

  final Map<String, DateTime> _lastSyncAt = {};
  final Map<String, int> _silentFailures = {};

  static const Duration _entrySyncCooldown = Duration(seconds: 30);
  static const int _maxSilentFailures = 3;

  String? activeRoomId;

  final Set<String> _fullSyncRooms = {};
  bool _fullSyncRoomsLoaded = false;

  /// 全局同步模式
  /// full（默认，完整补拉）/ browsing（仅浏览，不补拉历史）
  bool get _browsingSyncMode =>
      SettingsService.instance.getValue<String>(
        'syncMode',
        defaultSyncMode(),
      ) ==
      'browsing';

  /// 该房间当前是否完整同步
  bool isFullSyncRoom(String roomId) {
    if (!_browsingSyncMode) return true;
    return _fullSyncRooms.contains(roomId) || roomId == activeRoomId;
  }

  Future<void> loadFullSyncRooms() async {
    if (_fullSyncRoomsLoaded) return;
    try {
      final rooms = await LocalMessageStore.instance.loadSyncEnabledRooms();
      _fullSyncRooms.addAll(rooms);
      _fullSyncRoomsLoaded = true;
    } catch (e) {
      talker.warning('MessageSyncService: load sync-enabled rooms failed $e');
    }
  }

  Future<void> markRoomFullySynced(String roomId) async {
    if (_fullSyncRooms.contains(roomId)) return;
    _fullSyncRooms.add(roomId);
    try {
      await LocalMessageStore.instance.setRoomSyncEnabled(roomId, true);
    } catch (e) {
      talker.warning('MessageSyncService: persist sync-enabled room failed $e');
    }
  }

  /// 仅可见同步
  bool isSyncingFor(String roomId) => _visibleSyncs.containsKey(roomId);

  int syncedCountFor(String roomId) => _syncedCount[roomId] ?? 0;

  int batchRoundFor(String roomId) => _batchRound[roomId] ?? 0;

  /// 同步刚结束
  bool syncJustCompletedFor(String roomId) => _completedAt.containsKey(roomId);

  /// 该房间是否有待补的 seq 缺口
  /// 即聊天有更新
  bool hasPendingGapsFor(String roomId) =>
      _queuedMissing[roomId]?.isNotEmpty ?? false;

  /// 距上次手动进入聊天触发的显式同步
  bool isWithinSyncCooldown(
    String roomId, [
    Duration cooldown = _entrySyncCooldown,
  ]) {
    final last = _lastSyncAt[roomId];
    if (last == null) return false;
    return DateTime.now().difference(last) < cooldown;
  }

  /// 记录手动进入聊天触发的显式同步时间
  void recordEntrySync(String roomId) {
    _lastSyncAt[roomId] = DateTime.now();
  }

  /// 冷却期内的后台静默增量补拉
  Future<void> silentSyncRoom(
    String roomId, {
    bool ignoreBackoff = false,
  }) async {
    if (!isFullSyncRoom(roomId)) return;
    if (_syncingRooms.contains(roomId) || _latestSeq[roomId] == null) return;
    if (!ignoreBackoff &&
        (_silentFailures[roomId] ?? 0) >= _maxSilentFailures) {
      return;
    }
    final ok = await _syncRoomIncremental(roomId, silent: true);
    if (ok) {
      _silentFailures.remove(roomId);
    } else if (!isRateLimited) {
      _silentFailures[roomId] = (_silentFailures[roomId] ?? 0) + 1;
    }
  }

  void _noteRateLimited(
    TfRateLimitException error, {
    Iterable<String> roomIds = const [],
  }) {
    final seconds = (error.retryAfterSeconds ?? 10).clamp(1, 300);
    final delay = Duration(seconds: seconds);
    final until = DateTime.now().add(delay);
    final previousUntil = _rateLimitedUntil;
    if (previousUntil == null || until.isAfter(previousUntil)) {
      _rateLimitedUntil = until;
      _rateLimitRetryTimer?.cancel();
      _rateLimitRetryTimer = Timer(delay, () {
        _rateLimitRetryTimer = null;
        _rateLimitedUntil = null;
        final rooms = _rateLimitPendingRooms.toList();
        _rateLimitPendingRooms.clear();
        if (rooms.isEmpty) return;
        unawaited(resyncAfterReconnect(rooms));
      });
      talker.warning(
        'MessageSyncService: server rate limited, defer sync '
        '${delay.inSeconds}s',
      );
    }
    _rateLimitPendingRooms.addAll(roomIds);
  }

  void _scheduleRateLimitRetry(Iterable<String> roomIds) {
    _rateLimitPendingRooms.addAll(roomIds);
    if (_rateLimitRetryTimer?.isActive ?? false) return;
    final until = _rateLimitedUntil;
    final delay = until == null
        ? const Duration(seconds: 5)
        : until.difference(DateTime.now());
    final wait = delay.isNegative ? Duration.zero : delay;
    _rateLimitRetryTimer = Timer(wait, () {
      _rateLimitRetryTimer = null;
      _rateLimitedUntil = null;
      final rooms = _rateLimitPendingRooms.toList();
      _rateLimitPendingRooms.clear();
      if (rooms.isEmpty) return;
      unawaited(resyncAfterReconnect(rooms));
    });
  }

  void _beginSync(String roomId, {bool visible = true}) {
    _activeSyncs[roomId] = (_activeSyncs[roomId] ?? 0) + 1;
    if (visible) {
      _visibleSyncs[roomId] = (_visibleSyncs[roomId] ?? 0) + 1;
      _syncedCount[roomId] = 0;
      _batchRound[roomId] = 0;
      _completedAt.remove(roomId);
      _phaseTimers[roomId]?.cancel();
      _phaseTimers.remove(roomId);
    }
    notifyListeners();
  }

  void _endSync(String roomId, {bool visible = true}) {
    final count = (_activeSyncs[roomId] ?? 1) - 1;
    if (count <= 0) {
      _activeSyncs.remove(roomId);
      _flushPendingSynced(roomId);
    } else {
      _activeSyncs[roomId] = count;
    }
    if (visible) {
      final visibleCount = (_visibleSyncs[roomId] ?? 1) - 1;
      if (visibleCount <= 0) {
        _visibleSyncs.remove(roomId);
        _completedAt[roomId] = DateTime.now();
        _phaseTimers[roomId] = Timer(const Duration(milliseconds: 1500), () {
          _completedAt.remove(roomId);
          notifyListeners();
        });
      } else {
        _visibleSyncs[roomId] = visibleCount;
      }
    }
    notifyListeners();
  }

  void _flushPendingSynced(String roomId) {
    final pending = _pendingSynced.remove(roomId);
    if (pending == null || pending.isEmpty) return;
    ChatDataService.instance.processSyncedMessages(roomId, pending);
  }

  void _recordSyncBatch(String roomId, int messageCount) {
    if (!_visibleSyncs.containsKey(roomId)) return;
    _syncedCount[roomId] = (_syncedCount[roomId] ?? 0) + messageCount;
    _batchRound[roomId] = (_batchRound[roomId] ?? 0) + 1;
    // 积压过量时
    final pending = _pendingSynced[roomId];
    if (pending != null && pending.length >= _pendingFlushThreshold) {
      _pendingSynced.remove(roomId);
      ChatDataService.instance.processSyncedMessages(roomId, pending);
    }
    notifyListeners();
  }

  /// 单次允许逐条记录的最大缺口跨度
  static const int _maxGapSpan = 200;

  /// 推进房间
  void registerRoomSeq(String roomId, int? roomSeq, {bool recordGaps = false}) {
    if (roomSeq == null || roomSeq <= 0) return;
    final current = _latestSeq[roomId];
    if (current == null) {
      _latestSeq[roomId] = roomSeq;
      return;
    }
    if (roomSeq <= current) return;

    if (recordGaps && isFullSyncRoom(roomId) && roomSeq > current + 1) {
      final span = roomSeq - current - 1;
      if (span <= _maxGapSpan) {
        final missing = _queuedMissing.putIfAbsent(roomId, () => <int>{});
        final forgotten = _forgottenMissing[roomId];
        for (var value = current + 1; value < roomSeq; value++) {
          if (forgotten == null || !forgotten.contains(value)) {
            missing.add(value);
          }
        }
        unawaited(_syncMissing(roomId));
      } else if (_syncingRooms.contains(roomId)) {
        // 同步进行中
        talker.warning(
          'MessageSyncService: defer $span-sized gap in $roomId (sync in flight)',
        );
        return;
      } else {
        // 跨度超出。
        unawaited(_syncRoomIncremental(roomId, silent: true));
      }
    }
    _latestSeq[roomId] = roomSeq;
  }

  int? lastSeqOf(String roomId) => _latestSeq[roomId];

  void forgetMissingSeq(String roomId, int seq) {
    if (seq <= 0) return;
    _queuedMissing[roomId]?.remove(seq);
    _inFlightMissing[roomId]?.remove(seq);
    _forgottenMissing.putIfAbsent(roomId, () => {}).add(seq);
  }

  /// 房间的 seq 空间被服务器重编
  void resetRoom(String roomId) {
    _latestSeq.remove(roomId);
    _queuedMissing.remove(roomId);
    _inFlightMissing.remove(roomId);
    _forgottenMissing.remove(roomId);
    _syncingRooms.remove(roomId);
    _retryTimers.remove(roomId)?.cancel();
    _retryAttempts.remove(roomId);
    _activeSyncs.remove(roomId);
    _syncedCount.remove(roomId);
    _batchRound.remove(roomId);
    _completedAt.remove(roomId);
    _phaseTimers.remove(roomId)?.cancel();
    _pendingSynced.remove(roomId);
    _visibleSyncs.remove(roomId);
    _lastSyncAt.remove(roomId);
    _silentFailures.remove(roomId);
    _fullSyncRooms.remove(roomId);
    _rateLimitPendingRooms.remove(roomId);
    notifyListeners();
  }

  void clear() {
    _latestSeq.clear();
    _queuedMissing.clear();
    _inFlightMissing.clear();
    _forgottenMissing.clear();
    _syncingRooms.clear();
    for (final timer in _retryTimers.values) {
      timer.cancel();
    }
    _retryTimers.clear();
    _retryAttempts.clear();
    _activeSyncs.clear();
    _syncedCount.clear();
    _batchRound.clear();
    _completedAt.clear();
    for (final timer in _phaseTimers.values) {
      timer.cancel();
    }
    _phaseTimers.clear();
    _pendingSynced.clear();
    _visibleSyncs.clear();
    _lastSyncAt.clear();
    _silentFailures.clear();
    _fullSyncRooms.clear();
    _fullSyncRoomsLoaded = false;
    _rateLimitedUntil = null;
    _rateLimitRetryTimer?.cancel();
    _rateLimitRetryTimer = null;
    _rateLimitPendingRooms.clear();
    notifyListeners();
  }

  void observeMessage(String roomId, ChatMessage message) {
    final seq = message.roomSeq;
    if (seq == null || seq <= 0) return;

    final latest = _latestSeq[roomId];
    if (latest == null) {
      _latestSeq[roomId] = seq;
      return;
    }
    if (seq <= latest) {
      // 迟到的消息到达
      final queued = _queuedMissing[roomId];
      if (queued != null && queued.remove(seq) && queued.isEmpty) {
        _queuedMissing.remove(roomId);
      }
      return;
    }

    // 仅浏览模式且未升级的房间
    if (!isFullSyncRoom(roomId)) {
      _latestSeq[roomId] = seq;
      return;
    }

    if (seq > latest + 1) {
      registerRoomSeq(roomId, seq, recordGaps: true);
      return;
    }
    _latestSeq[roomId] = seq;
  }

  /// 按顺序恢复所有已知房间，并同时消费已记录的缺口
  Future<void> resyncAfterReconnect([
    Iterable<String> knownRoomIds = const [],
  ]) async {
    final roomIds = <String>{
      ...knownRoomIds,
      ?activeRoomId,
      ..._queuedMissing.keys,
    }.toList();
    for (var i = 0; i < roomIds.length; i++) {
      final roomId = roomIds[i];
      if (!isFullSyncRoom(roomId)) continue;
      if (isRateLimited) {
        _scheduleRateLimitRetry(roomIds.sublist(i));
        break;
      }
      await _syncMissing(roomId);
      if (isRateLimited) {
        _scheduleRateLimitRetry(roomIds.sublist(i));
        break;
      }
      if (_queuedMissing[roomId]?.isNotEmpty == true) continue;
      await _syncRoomIncremental(roomId);
      if (isRateLimited) {
        _scheduleRateLimitRetry(roomIds.sublist(i + 1));
        break;
      }
    }
  }

  /// 旧数据只有 last_mid 时，从该消息之后完整分页迁移到 room_seq
  Future<void> syncRoomFromMid(String roomId, int lastMid) =>
      _syncRoomIncremental(roomId, lastMid: lastMid);

  Future<void> _syncMissing(String roomId) async {
    final missing = _queuedMissing[roomId];
    if (missing == null || missing.isEmpty) return;
    if (_syncingRooms.contains(roomId)) return;
    if (isRateLimited) {
      _scheduleRateLimitRetry([roomId]);
      return;
    }

    final uid = _uidProvider();
    final password = _passwordProvider();
    if (uid == null || password == null) return;

    _syncingRooms.add(roomId);
    _beginSync(roomId);
    try {
      while (true) {
        final batch = _queuedMissing[roomId];
        if (batch == null || batch.isEmpty) break;
        final sorted = batch.toList()..sort();
        final requested = sorted.take(_syncBatchSize).toList();
        final remaining = requested.toSet();
        _queuedMissing[roomId] = sorted.skip(_syncBatchSize).toSet();
        _inFlightMissing.putIfAbsent(roomId, () => {}).addAll(requested);

        var retry = false;
        try {
          var hasMore = true;
          while (hasMore && remaining.isNotEmpty) {
            final ranges = _compressRanges(remaining.toList()..sort());
            final result = await _fetchMessages(
              MessageSyncRequest(
                uid: uid,
                password: password,
                roomId: roomId,
                lastSeq: _latestSeq[roomId] ?? 0,
                missingSequences: ranges.singles,
                missingSequenceRanges: ranges.ranges,
                limit: _syncBatchSize,
              ),
            );
            if (result.messages.isNotEmpty) {
              _processMessages(roomId, result.messages);
              _recordSyncBatch(roomId, result.messages.length);
            }
            var madeProgress = false;
            for (final message in result.messages) {
              final seq = message.roomSeq;
              if (seq != null) {
                registerRoomSeq(roomId, seq, recordGaps: false);
                madeProgress = remaining.remove(seq) || madeProgress;
              }
            }
            // 服务端 seq 空间只增不减（u must follow it！），
            final gone = remaining
                .where((seq) => seq < result.currentSeq)
                .toSet();
            if (gone.isNotEmpty) {
              talker.info(
                'MessageSyncService: dropped permanently missing seqs '
                '$gone in $roomId',
              );
              remaining.removeAll(gone);
              _forgottenMissing.putIfAbsent(roomId, () => {}).addAll(gone);
            }
            hasMore = result.hasMore;
            if (remaining.isNotEmpty && !hasMore) {
              retry = true;
              break;
            }
            if (hasMore && !madeProgress && remaining.isNotEmpty) {
              throw StateError('Gap sync did not advance for $roomId');
            }
            if (hasMore) await Future<void>.delayed(_pageDelay);
          }
        } catch (e, stack) {
          if (e is TfRateLimitException) {
            _noteRateLimited(e, roomIds: [roomId]);
          } else {
            talker.error(
              'MessageSyncService gap sync failed for $roomId',
              e,
              stack,
            );
          }
          retry = true;
        } finally {
          _inFlightMissing.putIfAbsent(roomId, () => {}).removeAll(requested);
        }
        if (retry) {
          final forgotten = _forgottenMissing[roomId];
          if (forgotten != null && forgotten.isNotEmpty) {
            remaining.removeAll(forgotten);
          }
          _queuedMissing.putIfAbsent(roomId, () => {}).addAll(remaining);
          if (isRateLimited) {
            _scheduleRateLimitRetry([roomId]);
          } else {
            _scheduleRetry(roomId);
          }
          break;
        }
      }
    } finally {
      _syncingRooms.remove(roomId);
      // 本轮把缺口队列清空
      final queued = _queuedMissing[roomId];
      if (queued == null || queued.isEmpty) {
        _retryAttempts.remove(roomId);
      }
      // bulk action processing complete!
      // ——GitHub Notifications
      //
      _pruneForgotten(roomId);
      _endSync(roomId);
    }
  }

  void _pruneForgotten(String roomId) {
    final forgotten = _forgottenMissing[roomId];
    if (forgotten == null || forgotten.isEmpty) return;
    final watermark = _latestSeq[roomId];
    if (watermark == null) return;
    forgotten.removeWhere((seq) => seq <= watermark);
    if (forgotten.isEmpty) _forgottenMissing.remove(roomId);
  }

  Future<bool> _syncRoomIncremental(
    String roomId, {
    int? lastMid,
    bool silent = false,
  }) async {
    if (_syncingRooms.contains(roomId)) return false;
    final uid = _uidProvider();
    final password = _passwordProvider();
    if (uid == null || password == null) return false;

    final baseline = _latestSeq[roomId];
    if (baseline == null && lastMid == null) {
      talker.info(
        'MessageSyncService: skip incremental sync for $roomId (no baseline)',
      );
      return false;
    }
    if (isRateLimited) {
      _scheduleRateLimitRetry([roomId]);
      return false;
    }

    _syncingRooms.add(roomId);
    _beginSync(roomId, visible: !silent);
    var cursor = baseline ?? 0;
    var requestLastMid = lastMid;
    var ok = false;
    try {
      var hasMore = true;
      while (hasMore) {
        final previousCursor = cursor;
        final result = await _fetchMessages(
          MessageSyncRequest(
            uid: uid,
            password: password,
            roomId: roomId,
            lastSeq: cursor,
            lastMid: requestLastMid,
            limit: _syncBatchSize,
          ),
        );
        requestLastMid = null;

        // seq 空间重编
        if (cursor > 0 && result.messages.isNotEmpty) {
          final firstSeq = _minRoomSeq(result.messages);
          if (firstSeq != null &&
              firstSeq > cursor + 1 + _seqJumpTolerance) {
            talker.warning(
              'MessageSyncService: seq space renumbered for $roomId '
              '(cursor=$cursor first=$firstSeq current=${result.currentSeq}); '
              'jumping to current baseline instead of full resync',
            );
            await _adoptRenumberedSeqSpace(roomId, result, firstSeq);
            ok = true;
            return true;
          }
        }

        if (result.messages.isNotEmpty) {
          _processMessages(roomId, result.messages);
          _recordSyncBatch(roomId, result.messages.length);
          for (final message in result.messages) {
            final seq = message.roomSeq;
            if (seq != null) cursor = max(cursor, seq);
          }
        } else if (lastMid != null && previousCursor == 0 && !result.hasMore) {
          // last_mid 后没有新消息时
          //current_seq 该旧消息唯一可用
          cursor = result.currentSeq;
        }

        hasMore = result.hasMore;
        if (hasMore && cursor <= previousCursor) {
          throw StateError('Message sync did not advance for $roomId');
        }
        if (hasMore) await Future<void>.delayed(_pageDelay);
      }

      if (cursor > 0) {
        registerRoomSeq(roomId, cursor, recordGaps: false);
        await _saveSyncPoint(roomId, cursor);
      }
      ok = true;
    } catch (e, stack) {
      if (e is TfRateLimitException) {
        _noteRateLimited(e, roomIds: [roomId]);
      } else {
        talker.error(
          'MessageSyncService incremental sync failed for $roomId',
          e,
          stack,
        );
      }
    } finally {
      _syncingRooms.remove(roomId);
      _endSync(roomId, visible: !silent);
    }
    return ok;
  }

  Future<void> adoptServerBaseline(String roomId, int seq) async {
    if (seq <= 0 || _latestSeq.containsKey(roomId)) return;
    registerRoomSeq(roomId, seq, recordGaps: false);
    await _saveSyncPoint(roomId, seq);
  }

  /// 没有任何本地同步点的新房间
  Future<void> establishBaseline(String roomId) async {
    if (_latestSeq.containsKey(roomId)) return;
    final uid = _uidProvider();
    final password = _passwordProvider();
    if (uid == null || password == null) return;
    if (isRateLimited) {
      _scheduleRateLimitRetry([roomId]);
      return;
    }
    _beginSync(roomId);
    try {
      final result = await _fetchMessages(
        MessageSyncRequest(
          uid: uid,
          password: password,
          roomId: roomId,
          limit: 1,
        ),
      );
      registerRoomSeq(roomId, result.currentSeq, recordGaps: false);
      if (result.currentSeq > 0) {
        await _saveSyncPoint(roomId, result.currentSeq);
      }
    } catch (e, stack) {
      if (e is TfRateLimitException) {
        _noteRateLimited(e, roomIds: [roomId]);
      } else {
        talker.error(
          'MessageSyncService baseline failed for $roomId',
          e,
          stack,
        );
      }
    } finally {
      _endSync(roomId);
    }
  }

  Future<MessageSyncResult> _fetchMessages(MessageSyncRequest request) async {
    final override = _fetchMessagesOverride;
    if (override != null) return override(request);
    final result = await TfApiClient.instance.syncMessages(
      request.uid,
      request.password,
      request.roomId,
      lastSeq: request.lastSeq,
      lastMid: request.lastMid,
      missingSequences: request.missingSequences,
      missingSequenceRanges: request.missingSequenceRanges,
      limit: request.limit,
      throwOnFailure: true,
    );
    // 任何成功拉取都解除静默放弃
    _silentFailures.remove(request.roomId);
    return result;
  }

  void _processMessages(String roomId, List<ChatMessage> messages) {
    final override = _processMessagesOverride;
    if (override != null) {
      override(roomId, messages);
      return;
    }
    if (_activeSyncs.containsKey(roomId)) {
      _pendingSynced.putIfAbsent(roomId, () => []).addAll(messages);
      return;
    }
    ChatDataService.instance.processSyncedMessages(roomId, messages);
  }

  Future<void> _saveSyncPoint(String roomId, int seq) {
    final override = _saveSyncPointOverride;
    if (override != null) return override(roomId, seq);
    return LocalMessageStore.instance.saveRoomSyncPoint(roomId, seq);
  }

  /// 增量同步首个响应若显示编号跳变（seq 空间整体重编/抬升）
  /// 直接跳到服务器当前
  Future<void> _adoptRenumberedSeqSpace(
    String roomId,
    MessageSyncResult result,
    int firstSeq,
  ) async {
    final target =
        result.currentSeq > firstSeq ? result.currentSeq : firstSeq;
    _queuedMissing.remove(roomId);
    _inFlightMissing.remove(roomId);
    _forgottenMissing.remove(roomId);
    _retryTimers.remove(roomId)?.cancel();
    _retryAttempts.remove(roomId);
    _latestSeq[roomId] = target;
    try {
      await _saveSyncPoint(roomId, target);
    } catch (e) {
      // 保存失败
      talker.warning(
        'MessageSyncService: save renumbered sync point failed for '
        '$roomId: $e',
      );
    }
    final override = _onSeqRenumberedOverride;
    if (override != null) {
      await override(roomId, target);
    } else {
      await ChatDataService.instance.handleSyncSeqSpaceRenumbered(roomId);
    }
    notifyListeners();
  }

  static int? _minRoomSeq(List<ChatMessage> messages) {
    int? minSeq;
    for (final message in messages) {
      final seq = message.roomSeq;
      if (seq != null && (minSeq == null || seq < minSeq)) {
        minSeq = seq;
      }
    }
    return minSeq;
  }

  void _scheduleRetry(String roomId) {
    final existing = _retryTimers[roomId];
    if (existing?.isActive == true) return;
    final attempt = (_retryAttempts[roomId] ?? 0) + 1;
    _retryAttempts[roomId] = attempt;
    if (attempt > _maxRetryAttempts) {
      // 服务端长时间不可用
      talker.warning(
        'MessageSyncService: retry limit reached for $roomId, '
        'will retry on next reconnect or room entry',
      );
      _retryAttempts.remove(roomId);
      return;
    }
    final delayMs = _retryDelay.inMilliseconds * (1 << (attempt - 1));
    var delay = Duration(milliseconds: delayMs);
    if (_retryDelay < _maxRetryDelay && delay > _maxRetryDelay) {
      delay = _maxRetryDelay;
    }
    _retryTimers[roomId] = Timer(delay, () {
      _retryTimers.remove(roomId);
      unawaited(_syncMissing(roomId));
    });
  }

  @visibleForTesting
  void queueMissingForTesting(String roomId, Iterable<int> sequences) {
    _queuedMissing.putIfAbsent(roomId, () => {}).addAll(sequences);
  }

  @visibleForTesting
  Set<int> queuedMissingForTesting(String roomId) =>
      Set.unmodifiable(_queuedMissing[roomId] ?? const {});

  @visibleForTesting
  int retryAttemptsForTesting(String roomId) => _retryAttempts[roomId] ?? 0;

  @visibleForTesting
  Future<void> syncMissingForTesting(String roomId) => _syncMissing(roomId);

  @visibleForTesting
  Future<void> syncRoomIncrementalForTesting(String roomId) =>
      _syncRoomIncremental(roomId);

  static ({List<int> singles, List<Map<String, int>> ranges}) _compressRanges(
    List<int> sorted,
  ) => compressMissingRanges(sorted);

  static ({List<int> singles, List<Map<String, int>> ranges})
  compressMissingRanges(List<int> sorted) {
    final singles = <int>[];
    final ranges = <Map<String, int>>[];
    var i = 0;
    while (i < sorted.length) {
      var j = i;
      while (j + 1 < sorted.length && sorted[j + 1] == sorted[j] + 1) {
        j++;
      }
      if (i == j) {
        singles.add(sorted[i]);
      } else {
        ranges.add({'start_seq': sorted[i], 'end_seq': sorted[j]});
      }
      i = j + 1;
    }
    return (singles: singles, ranges: ranges);
  }
}
