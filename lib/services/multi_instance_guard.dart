import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:path_provider/path_provider.dart';

import '../models/settings_service.dart';
import '../utils/talker.dart';
import 'rsa_key_trust_service.dart';

/// 多开
class MultiInstanceGuard {
  static final MultiInstanceGuard instance = MultiInstanceGuard._();

  MultiInstanceGuard._();

  /// 开启条件
  bool get _enabled {
    if (kIsWeb) return false;
    if (!(Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
      return false;
    }
    return SettingsService.instance.getValue<bool>(
      'allowMultipleInstances',
      false,
    );
  }

  static const _registryFileName = 'multi_instance_registry.json';
  static const _lockFileName = 'multi_instance_registry.lock';

  /// 心跳间隔
  static const Duration _heartbeatEvery = Duration(seconds: 15);

  static const int _staleAfterMs = 45000;

  /// 进程唯一实例 id
  String? _instanceIdCache;
  String get _instanceId =>
      _instanceIdCache ??= '$pid-${DateTime.now().microsecondsSinceEpoch}';

  Timer? _heartbeatTimer;
  Map<String, dynamic>? _claim;

  /// 尝试抢占
  Future<bool> acquire({required int uid, required String username}) async {
    if (!_enabled) return true;
    try {
      final server = await RsaKeyTrustService.currentAuthority();
      final now = DateTime.now().millisecondsSinceEpoch;
      final acquired = await _withRegistryLock(() async {
        final entries = await _readRegistry();
        await _pruneStaleEntries(entries, now);
        if (hasConflict(entries, server, uid, _instanceId)) return false;
        // 清掉本进程可能残留的旧记录后重新登记。
        entries.removeWhere((e) => e[kInst] == _instanceId);
        final claim = <String, dynamic>{
          kInst: _instanceId,
          kPid: pid,
          kServer: server,
          kUid: uid,
          kUser: username,
          kTs: now,
        };
        entries.add(claim);
        await _writeRegistry(entries);
        _claim = claim;
        return true;
      });
      if (acquired) {
        _startHeartbeat();
      } else {
        talker.info(
          'MultiInstanceGuard: (server=$server, uid=$uid) is already held by '
          'another instance; rejecting.',
        );
      }
      return acquired;
    } catch (error, stackTrace) {
      talker.warning(
        'MultiInstanceGuard.acquire failed; allowing anyway.',
        error,
        stackTrace,
      );
      return true;
    }
  }

  /// 释放本实例
  Future<void> release() async {
    _stopHeartbeat();
    final claim = _claim;
    _claim = null;
    if (claim == null) return;
    try {
      await _withRegistryLock(() async {
        final entries = await _readRegistry();
        entries.removeWhere((e) => e[kInst] == claim[kInst]);
        await _writeRegistry(entries);
      });
    } catch (error, stackTrace) {
      // 只影响过期时间，下次会被清理，不阻塞登出。
      talker.warning('MultiInstanceGuard.release failed.', error, stackTrace);
    }
  }

  void _startHeartbeat() {
    _stopHeartbeat();
    _heartbeatTimer = Timer.periodic(_heartbeatEvery, (_) {
      unawaited(_refreshClaim());
    });
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  Future<void> _refreshClaim() async {
    final claim = _claim;
    if (!_enabled || claim == null) return;
    try {
      await _withRegistryLock(() async {
        final entries = await _readRegistry();
        final now = DateTime.now().millisecondsSinceEpoch;
        await _pruneStaleEntries(entries, now);
        final index = entries.indexWhere(
          (e) =>
              e[kInst] == claim[kInst] &&
              e[kServer] == claim[kServer] &&
              e[kUid] == claim[kUid],
        );
        final refreshed = Map<String, dynamic>.from(claim)..[kTs] = now;
        if (index < 0) {
          entries.add(refreshed);
        } else {
          entries[index] = refreshed;
        }
        await _writeRegistry(entries);
      });
    } catch (error, stackTrace) {
      talker.warning(
        'MultiInstanceGuard heartbeat refresh failed.',
        error,
        stackTrace,
      );
    }
  }

  /// 串行化 registry 的读改写：锁一个独立文件，锁内再用 File API 读写 JSON。
  Future<T> _withRegistryLock<T>(Future<T> Function() action) async {
    final dir = await getApplicationSupportDirectory();
    final lockFile = File(
      '${dir.path}${Platform.pathSeparator}$_lockFileName',
    );
    RandomAccessFile? raf;
    try {
      raf = await lockFile.open(mode: FileMode.append);
      await raf.lock(FileLock.exclusive);
      return await action();
    } finally {
      try {
        await raf?.unlock();
      } catch (_) {}
      try {
        await raf?.close();
      } catch (_) {}
    }
  }

  Future<List<Map<String, dynamic>>> _readRegistry() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(
      '${dir.path}${Platform.pathSeparator}$_registryFileName',
    );
    if (!await file.exists()) return <Map<String, dynamic>>[];
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return <Map<String, dynamic>>[];
      final entries = <Map<String, dynamic>>[];
      for (final raw in decoded) {
        if (raw is Map) {
          entries.add(Map<String, dynamic>.from(raw));
        }
      }
      return entries;
    } catch (error, stackTrace) {
      // 文件损坏按空处理，避免影响登录。
      talker.warning(
        'MultiInstanceGuard registry unreadable; treating as empty.',
        error,
        stackTrace,
      );
      return <Map<String, dynamic>>[];
    }
  }

  Future<void> _writeRegistry(List<Map<String, dynamic>> entries) async {
    final dir = await getApplicationSupportDirectory();
    final file = File(
      '${dir.path}${Platform.pathSeparator}$_registryFileName',
    );
    await file.writeAsString(jsonEncode(entries), flush: true);
  }

  // registry 单条记录的字段名。
  static const String kInst = 'inst';
  static const String kPid = 'pid';
  static const String kServer = 'server';
  static const String kUid = 'uid';
  static const String kUser = 'user';
  static const String kTs = 'ts';
  Future<void> _pruneStaleEntries(
    List<Map<String, dynamic>> entries,
    int nowMs,
  ) async {
    pruneRegistry(entries, nowMs);
    await pruneDeadEntries(
      entries,
      currentPid: pid,
      currentInst: _instanceId,
      isAlive: _isProcessAlive,
    );
  }

  /// 清理所属进程已结束的占用记录
  @visibleForTesting
  static Future<void> pruneDeadEntries(
    List<Map<String, dynamic>> entries, {
    required int currentPid,
    required String currentInst,
    required Future<bool> Function(int pid) isAlive,
  }) async {
    final aliveCache = <int, bool>{};
    final kept = <Map<String, dynamic>>[];
    for (final entry in entries) {
      final ownerPid = pidForEntry(entry);
      if (ownerPid != null) {
        if (ownerPid == currentPid) {
          // 同一进程只承载一个当前实例
          if (entry[kInst] != currentInst) continue;
        } else {
          final alive = aliveCache[ownerPid] ??= await isAlive(ownerPid);
          if (!alive) continue;
        }
      }
      kept.add(entry);
    }
    entries
      ..clear()
      ..addAll(kept);
  }

  /// 解析占用记录的所属进程 pid
  static int? pidForEntry(Map<String, dynamic> entry) {
    final rawPid = entry[kPid];
    if (rawPid is num) return rawPid.toInt();
    final inst = entry[kInst];
    if (inst is String) {
      final dash = inst.indexOf('-');
      if (dash > 0) return int.tryParse(inst.substring(0, dash));
    }
    return null;
  }

  static Future<bool> _isProcessAlive(int targetPid) async {
    if (targetPid <= 0) return false;
    if (targetPid == pid) return true;
    try {
      if (Platform.isWindows) {
        final result = await Process.run(
          'tasklist',
          ['/FI', 'PID eq $targetPid', '/NH', '/FO', 'CSV'],
        ).timeout(const Duration(seconds: 3));
        final output = '${result.stdout}';
        return output.contains('"$targetPid"');
      }
      final result = await Process.run(
        'kill',
        ['-0', '$targetPid'],
      ).timeout(const Duration(seconds: 3));
      return result.exitCode == 0;
    } catch (error, stackTrace) {
      // 探测失败
      talker.warning(
        'MultiInstanceGuard liveness probe failed for pid=$targetPid',
        error,
        stackTrace,
      );
      return true;
    }
  }

  static void pruneRegistry(
    List<Map<String, dynamic>> entries,
    int nowMs, {
    int staleAfterMs = _staleAfterMs,
  }) {
    final threshold = nowMs - staleAfterMs;
    entries.removeWhere((e) {
      final ts = e[kTs];
      return ts is num && ts.toInt() < threshold;
    });
  }

  /// 冲突判定
  static bool hasConflict(
    List<Map<String, dynamic>> entries,
    String candidateServer,
    int candidateUid,
    String ownInst,
  ) {
    return entries.any(
      (e) =>
          e[kInst] != ownInst &&
          e[kServer] == candidateServer &&
          e[kUid] == candidateUid,
    );
  }
}
