import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../utils/talker.dart';
import 'api/tf_api_client.dart';
import 'local_message_store.dart';
import 'multi_instance_guard.dart';
import 'secure_credentials.dart';
import 'token_refresh_manager.dart';

enum SavedSessionRestoreStatus { idle, restoring, succeeded, failed, skipped }

/// 已保存会话恢复失败的原因，用于 UI 区分提示。
enum RestoreFailureReason {
  none,
  tokenExpired,
  credentials,
  network,
  duplicateSession,

  /// 会话被其他设备（设备管理）登出
  sessionRevoked,

  /// 会话被登录设备数上限登出
  sessionReplaced,

  /// 会话被管理员强制登出
  sessionTerminated,
}

enum SessionEndReason {
  none,
  expired,
  revokedByDevice,
  replacedByLimit,
  terminatedByAdmin,
}

class _AuthSessionNotifier extends ChangeNotifier {
  void changed() => notifyListeners();
}

class AuthState extends ChangeNotifier {
  static AuthState? _instance;
  static AuthState get instance => _instance ??= AuthState._();
  AuthState._();

  static const _kTokenKey = 'auth_token';
  static const _kTokenExpiresAtKey = 'auth_token_expires_at';
  static const _kRefreshTokenKey = 'auth_refresh_token';
  static const _kRefreshExpiresAtKey = 'auth_refresh_expires_at';
  static const _kLegacyPasswordKey = 'auth_password';

  UserProfile? _currentUser;
  int? _uid;
  String? _token;
  int? _tokenExpiresAt;
  String? _refreshToken;
  int? _refreshExpiresAt;
  int _sessionEpoch = 0;
  Future<_AuthAttemptOutcome>? _reloginFuture;
  int? _rememberedUid;
  String? _rememberedUsername;
  SavedSessionRestoreStatus _savedSessionRestoreStatus =
      SavedSessionRestoreStatus.idle;
  RestoreFailureReason _restoreFailureReason = RestoreFailureReason.none;
  bool _sessionEndedNotice = false;
  SessionEndReason _sessionEndReason = SessionEndReason.none;
  SessionEndReason _pendingSessionEndReason = SessionEndReason.none;
  String? _deferredTriggerErrorCode;
  bool _lastRefreshWasNetworkError = false;
  int _avatarVersion = 0;
  final _sessionNotifier = _AuthSessionNotifier();
  Future<_AuthAttemptOutcome>? _refreshOutcomeFuture;

  UserProfile? get currentUser => _currentUser;
  int? get uid => _uid;

  /// 已保存会话的 uid
  ///
  /// 通知栏快捷回复这类后台 isolate 不会执行 `main()`
  int? get rememberedUid => _rememberedUid;

  String? get password => _uid == null ? null : '';
  String? get token => _token;
  int? get tokenExpiresAt => _tokenExpiresAt;
  String? get refreshToken => _refreshToken;
  String? get rememberedUsername => _rememberedUsername;
  bool get hasStoredCredentials =>
      _rememberedUid != null && _token != null;
  bool get isAwaitingSavedSession =>
      hasStoredCredentials &&
      !isLoggedIn &&
      _savedSessionRestoreStatus != SavedSessionRestoreStatus.failed &&
      _savedSessionRestoreStatus != SavedSessionRestoreStatus.skipped;
  SavedSessionRestoreStatus get savedSessionRestoreStatus =>
      _savedSessionRestoreStatus;

  /// 已保存会话恢复失败的原因
  RestoreFailureReason get restoreFailureReason => _restoreFailureReason;

  /// 运行时会话失效的一次性提示标志
  bool get sessionEndedNotice => _sessionEndedNotice;

  /// 会话结束原因
  SessionEndReason get sessionEndReason => _sessionEndReason;
  bool get sessionEndedByServer =>
      _pendingSessionEndReason == SessionEndReason.revokedByDevice ||
      _pendingSessionEndReason == SessionEndReason.replacedByLimit ||
      _pendingSessionEndReason == SessionEndReason.terminatedByAdmin;

  /// 最近一次刷新是否因网络原因失败
  bool get lastRefreshWasNetworkError => _lastRefreshWasNetworkError;
  bool get isLoggedIn => _currentUser != null && _uid != null;
  bool get isBanned => _currentUser?.stat == 'banned';

  /// 是否具备管理员视图权限
  bool get isAdmin => _currentUser?.hasAdminAccess ?? false;
  Listenable get sessionListenable => _sessionNotifier;

  void _notifySessionChanged() {
    _sessionNotifier.changed();
    notifyListeners();
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _rememberedUid = prefs.getInt('auth_uid');
    _rememberedUsername = prefs.getString('auth_username');
    _tokenExpiresAt = prefs.getInt(_kTokenExpiresAtKey);
    _refreshExpiresAt = prefs.getInt(_kRefreshExpiresAtKey);
    await _loadSecrets(prefs);
    if (_rememberedUid != null && _token == null) {
      await _reloadSecretsFromSecure();
    }
    TfApiClient.instance.setAuthContext(token: _token);
    TfApiClient.instance.setTokenExpiredHandler(relogin);
    _savedSessionRestoreStatus = SavedSessionRestoreStatus.idle;
    _restoreFailureReason = RestoreFailureReason.none;
  }

  /// 强制重探安全存储并重读凭据
  Future<void> _reloadSecretsFromSecure() async {
    try {
      if (!await SecureCredentials.instance.probe(force: true)) return;
      final prefs = await SharedPreferences.getInstance();
      await _loadSecrets(prefs);
      TfApiClient.instance.setAuthContext(token: _token);
    } catch (e) {
      talker.warning('AuthState: reloading secure credentials failed: $e');
    }
  }

  Future<void> _loadSecrets(SharedPreferences prefs) async {
    final secure = SecureCredentials.instance;
    const keys = [_kTokenKey, _kRefreshTokenKey];
    String? nonEmpty(String? value) =>
        (value == null || value.isEmpty) ? null : value;

    if (await secure.probe()) {
      // 清理历史遗留的密码存储
      await secure.delete(_kLegacyPasswordKey);
      final stored = await secure.readAll(keys);
      final plaintext = {
        _kTokenKey: nonEmpty(prefs.getString(_kTokenKey)),
        _kRefreshTokenKey: nonEmpty(prefs.getString(_kRefreshTokenKey)),
      };
      _token = plaintext[_kTokenKey] ?? nonEmpty(stored[_kTokenKey]);
      _refreshToken =
          plaintext[_kRefreshTokenKey] ?? nonEmpty(stored[_kRefreshTokenKey]);

      for (final key in keys) {
        final value = plaintext[key];
        if (value == null) {
          // 明文里没有值（或只有一个空的占位）
          if (prefs.containsKey(key)) await prefs.remove(key);
          continue;
        }
        if (stored[key] == value) {
          // 安全存储里已经是同一个值
          await prefs.remove(key);
          continue;
        }
        final migrated = await secure.write(key, value);
        if (migrated) {
          await prefs.remove(key);
        } else {
          talker.warning(
            'AuthState: failed to move $key into secure storage, '
            'keeping the SharedPreferences copy for the next start',
          );
        }
      }
    } else {
      // 平台不支持安全存储
      _token = prefs.getString(_kTokenKey);
      _refreshToken = prefs.getString(_kRefreshTokenKey);
      if (_token != null) {
        talker.warning(
          'AuthState: secure storage unavailable, credentials stay in '
          'SharedPreferences on this platform',
        );
      }
    }
    // 旧版本曾把密码以明文/安全存储保存，启动时一并清除
    await prefs.remove(_kLegacyPasswordKey);
  }

  Future<bool> restoreSavedSession() async {
    if (_rememberedUid == null) return false;
    final epoch = _sessionEpoch;

    _savedSessionRestoreStatus = SavedSessionRestoreStatus.restoring;
    _pendingSessionEndReason = SessionEndReason.none;
    _notifySessionChanged();

    if (!hasStoredCredentials) {
      // 启动时安全存储探测失败
      await _reloadSecretsFromSecure();
    }
    if (!hasStoredCredentials) {
      talker.warning(
        'AuthState.restoreSavedSession: no readable credentials for uid=$_rememberedUid',
      );
      _restoreFailureReason = RestoreFailureReason.credentials;
      _savedSessionRestoreStatus = SavedSessionRestoreStatus.failed;
      _notifySessionChanged();
      return false;
    }

    final savedUid = _rememberedUid!;
    try {
      final profile = await TfApiClient.instance.getUserByUid(
        savedUid,
        avatarVersion: _avatarVersion,
      );

      if (_token != null) {
        // 仅支持 access token 会话恢复
        TfApiClient.instance.setAuthContext(token: _token);
        var valid = await TfApiClient.instance.validateToken();
        if (valid == null) {
          // 网络/服务器异常
          talker.warning(
            'AuthState.restoreSavedSession: network failure during JWT validation.',
          );
          _restoreFailureReason = RestoreFailureReason.network;
          _savedSessionRestoreStatus = SavedSessionRestoreStatus.failed;
          _notifySessionChanged();
          return false;
        }
        if (valid == false && _refreshToken != null && _refreshToken!.isNotEmpty) {
          _rememberedUsername ??= profile?.username;
          if (await refreshAccessToken(uid: savedUid)) {
            valid = true;
          } else if (lastRefreshWasNetworkError) {
            talker.warning(
              'AuthState.restoreSavedSession: refresh failed due to network.',
            );
            _restoreFailureReason = RestoreFailureReason.network;
            _savedSessionRestoreStatus = SavedSessionRestoreStatus.failed;
            _notifySessionChanged();
            return false;
          }
        }

        if (valid == true && profile != null) {
          // 多开互斥
          final acquired = await MultiInstanceGuard.instance.acquire(
            uid: savedUid,
            username: profile.username,
          );
          if (!acquired) {
            talker.info(
              'AuthState.restoreSavedSession: (server, uid=$savedUid) already held by another instance.',
            );
            _restoreFailureReason = RestoreFailureReason.duplicateSession;
            _savedSessionRestoreStatus = SavedSessionRestoreStatus.failed;
            _notifySessionChanged();
            return false;
          }
          final baseUrl = await TfApiClient.instance.getBaseUrl();
          if (epoch != _sessionEpoch) {
            // 恢复期间已经登出或切换了账号
            unawaited(MultiInstanceGuard.instance.release());
            talker.info(
              'AuthState.restoreSavedSession: session changed during restore, dropped.',
            );
            return false;
          }
          LocalMessageStore.instance.configureScope(baseUrl, savedUid);
          _uid = savedUid;
          _currentUser = profile;
          _rememberedUsername ??= profile.username;
          _savedSessionRestoreStatus = SavedSessionRestoreStatus.succeeded;
          _restoreFailureReason = RestoreFailureReason.none;
          // 启动 token 自动刷新
          TokenRefreshManager.instance.startAutoRefresh(_tokenExpiresAt);
          _notifySessionChanged();
          // 恢复成功后本人资料刷新
          unawaited(refreshProfile());
          return true;
        }
        // token 被服务器明确拒绝
        final endedReason = _takePendingSessionEndReason();
        _restoreFailureReason = switch (endedReason) {
          SessionEndReason.revokedByDevice =>
            RestoreFailureReason.sessionRevoked,
          SessionEndReason.replacedByLimit =>
            RestoreFailureReason.sessionReplaced,
          SessionEndReason.terminatedByAdmin =>
            RestoreFailureReason.sessionTerminated,
          _ => RestoreFailureReason.tokenExpired,
        };
        if (endedReason != SessionEndReason.none &&
            endedReason != SessionEndReason.expired) {
          await _forgetSavedSession();
        }
        talker.warning(
          'AuthState.restoreSavedSession: saved JWT was rejected by the server '
          '(${_restoreFailureReason.name}).',
        );
      } else {
        // 旧版 uid+password 恢复已移除，没有 access token 即无法恢复会话
        _restoreFailureReason = RestoreFailureReason.credentials;
        talker.warning(
          'AuthState.restoreSavedSession: no access token for uid=$savedUid.',
        );
      }
    } catch (e, stackTrace) {
      talker.error('AuthState.restoreSavedSession failed', e, stackTrace);
      // 网络/服务器异常
      // 保留凭据，由 UI 提供重试
      _restoreFailureReason = RestoreFailureReason.network;
      _savedSessionRestoreStatus = SavedSessionRestoreStatus.failed;
      _notifySessionChanged();
      return false;
    }

    _uid = null;
    _token = null;
    _tokenExpiresAt = null;
    _refreshToken = null;
    _refreshExpiresAt = null;
    _currentUser = null;
    TfApiClient.instance.setAuthContext(token: null);
    _savedSessionRestoreStatus = SavedSessionRestoreStatus.failed;
    _notifySessionChanged();
    return false;
  }

  void clearSavedSessionRestoreFailure() {
    if (_savedSessionRestoreStatus != SavedSessionRestoreStatus.failed) {
      return;
    }

    _savedSessionRestoreStatus = SavedSessionRestoreStatus.skipped;
    _restoreFailureReason = RestoreFailureReason.none;
    _notifySessionChanged();
  }
  void markSavedSessionRestoreSkipped() {
    if (_savedSessionRestoreStatus == SavedSessionRestoreStatus.succeeded ||
        _savedSessionRestoreStatus == SavedSessionRestoreStatus.skipped) {
      return;
    }
    _savedSessionRestoreStatus = SavedSessionRestoreStatus.skipped;
    _restoreFailureReason = RestoreFailureReason.none;
    _notifySessionChanged();
  }

  void clearSessionEndedNotice() {
    if (!_sessionEndedNotice) return;
    _sessionEndedNotice = false;
  }

  Future<String?> login(String username, String password) async {
    try {
      final profile = await TfApiClient.instance.getUserByUsername(username);
      if (profile == null) {
        return 'userNotFound';
      }

      final uid = int.tryParse(profile.uid);
      if (uid == null) return 'serverError';

      final result = await TfApiClient.instance.login(uid, password);
      if (result.error != null || result.token == null) {
        return switch (result.error) {
          'authFailed' => 'invalidCredentials',
          'tokenLimitReached' => 'sessionLimitReached',
          'pendingActivation' => 'pendingActivation',
          'accountBanned' => 'accountBanned',
          _ => 'networkError',
        };
      }

      // 多开互斥
      final acquired = await MultiInstanceGuard.instance.acquire(
        uid: uid,
        username: profile.username,
      );
      if (!acquired) {
        unawaited(TfApiClient.instance.logoutCurrentToken(result.token!));
        talker.info(
          'AuthState.login: (server, uid=$uid) already held by another instance; rejecting.',
        );
        return 'duplicateLogin';
      }

      _token = result.token;
      _tokenExpiresAt = result.expiresAt;
      _refreshToken = result.refreshToken;
      _refreshExpiresAt = result.refreshExpiresAt;
      TfApiClient.instance.setAuthContext(token: _token);

      final baseUrl = await TfApiClient.instance.getBaseUrl();
      // 会话落定
      _sessionEpoch++;
      LocalMessageStore.instance.configureScope(baseUrl, uid);
      _uid = uid;
      _currentUser = profile;
      _rememberedUid = uid;
      _rememberedUsername = profile.username;
      _savedSessionRestoreStatus = SavedSessionRestoreStatus.idle;
      _restoreFailureReason = RestoreFailureReason.none;
      _sessionEndedNotice = false;
      _sessionEndReason = SessionEndReason.none;
      _pendingSessionEndReason = SessionEndReason.none;

      final prefs = await SharedPreferences.getInstance();
      await _persistCredentials(
        prefs,
        uid: uid,
        username: profile.username,
      );

      // 启动 token 自动刷新
      TokenRefreshManager.instance.startAutoRefresh(_tokenExpiresAt);

      _notifySessionChanged();
      return null;
    } catch (e) {
      talker.error('AuthState.login failed', e);
      return 'networkError';
    }
  }

  /// 用外部登录平台（TouchFish Auth）的凭据换取本服务器会话
  Future<String?> loginWithExternalSession(String externalToken) async {
    final previousToken = _token;
    String? issuedToken;
    var committed = false;

    void rollback() {
      if (committed) return;
      TfApiClient.instance.setAuthContext(token: previousToken);
      // 同步切回
      _token = previousToken;
      if (issuedToken != null) {
        unawaited(TfApiClient.instance.logoutCurrentToken(issuedToken));
      }
    }

    try {
      final result = await TfApiClient.instance.loginWithExternalToken(
        externalToken,
      );
      if (result.error != null) {
        return switch (result.error!) {
          'externalNotLinked' => 'externalNotLinked',
          'externalTokenInvalid' => 'externalTokenInvalid',
          'userBanned' => 'userBanned',
          'pendingActivation' => 'pendingActivation',
          'tokenLimitReached' => 'sessionLimitReached',
          _ => 'networkError',
        };
      }
      if (result.token == null || result.refreshToken == null) {
        return 'serverError';
      }
      issuedToken = result.token;
      TfApiClient.instance.setAuthContext(token: result.token);

      final profile = await TfApiClient.instance.getSelfProfile();
      if (profile == null) {
        rollback();
        return 'serverError';
      }
      final uid = int.tryParse(profile.uid);
      if (uid == null) {
        rollback();
        return 'serverError';
      }

      final acquired = await MultiInstanceGuard.instance.acquire(
        uid: uid,
        username: profile.username,
      );
      if (!acquired) {
        rollback();
        return 'duplicateLogin';
      }

      // 校验全部通过
      _token = result.token;
      _tokenExpiresAt = result.expiresAt;
      _refreshToken = result.refreshToken;
      _refreshExpiresAt = result.refreshExpiresAt;
      TfApiClient.instance.setAuthContext(token: _token);

      final baseUrl = await TfApiClient.instance.getBaseUrl();
      // 会话落定
      _sessionEpoch++;
      LocalMessageStore.instance.configureScope(baseUrl, uid);
      _uid = uid;
      _currentUser = profile;
      _rememberedUid = uid;
      _rememberedUsername = profile.username;
      _savedSessionRestoreStatus = SavedSessionRestoreStatus.idle;
      _restoreFailureReason = RestoreFailureReason.none;
      _sessionEndedNotice = false;
      _sessionEndReason = SessionEndReason.none;
      _pendingSessionEndReason = SessionEndReason.none;

      final prefs = await SharedPreferences.getInstance();
      await _persistCredentials(
        prefs,
        uid: uid,
        username: profile.username,
      );

      TokenRefreshManager.instance.startAutoRefresh(_tokenExpiresAt);
      _notifySessionChanged();
      // 完成
      committed = true;
      return null;
    } catch (e) {
      rollback();
      talker.error('AuthState.loginWithExternalSession failed', e);
      return 'networkError';
    }
  }

  /// 静默重登
  Future<bool> relogin([String? triggerErrorCode]) async {
    if (_uid == null || _token == null) return false;
    final pending = _reloginFuture;
    if (pending != null) {
      final later = _reasonFromErrorCode(triggerErrorCode);
      if (later != SessionEndReason.none) {
        _escalatePendingReason(later);
        _deferredTriggerErrorCode = triggerErrorCode;
      }
      return await pending == _AuthAttemptOutcome.success;
    }
    final epoch = _sessionEpoch;
    final future = _doRelogin(triggerErrorCode: triggerErrorCode);
    _reloginFuture = future;
    try {
      final outcome = await future;
      if (epoch != _sessionEpoch) {
        _deferredTriggerErrorCode = null;
        talker.info('AuthState.relogin: session changed during relogin, dropped.');
        return false;
      }
      if (outcome == _AuthAttemptOutcome.authFailed) {
        final deferred = _reasonFromErrorCode(_deferredTriggerErrorCode);
        if (deferred != SessionEndReason.none) {
          _escalatePendingReason(deferred);
        }
        _deferredTriggerErrorCode = null;
        unawaited(_handleSessionEnded(_takePendingSessionEndReason()));
      } else if (outcome == _AuthAttemptOutcome.success) {
        _pendingSessionEndReason = SessionEndReason.none;
        _deferredTriggerErrorCode = null;
      }
      return outcome == _AuthAttemptOutcome.success;
    } finally {
      _reloginFuture = null;
    }
  }

  void _escalatePendingReason(SessionEndReason reason) {
    if (reason == SessionEndReason.none) return;
    if (_pendingSessionEndReason == SessionEndReason.none ||
        _pendingSessionEndReason == SessionEndReason.expired) {
      _pendingSessionEndReason = reason;
    }
  }

  SessionEndReason _takePendingSessionEndReason() {
    final reason = _pendingSessionEndReason;
    _pendingSessionEndReason = SessionEndReason.none;
    return reason;
  }

  static SessionEndReason _reasonFromErrorCode(String? code) {
    return switch (code) {
      'AUTH_SESSION_REPLACED' || 'session_replaced' =>
        SessionEndReason.replacedByLimit,
      'AUTH_SESSION_REVOKED' || 'session_revoked' =>
        SessionEndReason.revokedByDevice,
      'AUTH_SESSION_TERMINATED' || 'session_terminated' =>
        SessionEndReason.terminatedByAdmin,
      _ => SessionEndReason.none,
    };
  }

  /// 会话失效强制登出
  Future<void> _handleSessionEnded(SessionEndReason reason) async {
    if (_sessionEndedNotice) return;
    _sessionEndReason = reason == SessionEndReason.none
        ? SessionEndReason.expired
        : reason;
    _sessionEndedNotice = true;
    await logout();
  }
  Future<void> acknowledgeSessionEndedByServer() async {
    if (!sessionEndedByServer) return;
    await _handleSessionEnded(_takePendingSessionEndReason());
  }

  Future<_AuthAttemptOutcome> _doRelogin({String? triggerErrorCode}) async {
    _pendingSessionEndReason = _reasonFromErrorCode(triggerErrorCode);
    try {
      // 优先用 refresh token 轮换
      final refresh = await _refreshAccessTokenOutcome();
      if (refresh == _AuthAttemptOutcome.success) {
        TokenRefreshManager.instance.startAutoRefresh(_tokenExpiresAt);
        return _AuthAttemptOutcome.success;
      }
      if (refresh == _AuthAttemptOutcome.networkError) {
        _pendingSessionEndReason = SessionEndReason.none;
        return _AuthAttemptOutcome.networkError;
      }
      if (_pendingSessionEndReason != SessionEndReason.none &&
          _pendingSessionEndReason != SessionEndReason.expired) {
        return _AuthAttemptOutcome.authFailed;
      }

      // refresh token 被拒：旧的 uid+password 重登兜底已移除
      return _AuthAttemptOutcome.authFailed;
    } catch (e) {
      talker.error('AuthState.relogin failed', e);
      return _AuthAttemptOutcome.networkError;
    }
  }

  /// 用当前 refresh token 换
  Future<bool> refreshAccessToken({int? uid}) async {
    final outcome = await _refreshAccessTokenOutcome(uid: uid);
    return outcome == _AuthAttemptOutcome.success;
  }

  Future<_AuthAttemptOutcome> _refreshAccessTokenOutcome({int? uid}) {
    final targetUid = uid ?? _uid;
    if (targetUid == null || _token == null) {
      _lastRefreshWasNetworkError = false;
      return Future.value(_AuthAttemptOutcome.authFailed);
    }
    final pending = _refreshOutcomeFuture;
    if (pending != null) return pending;
    _lastRefreshWasNetworkError = false;
    late final Future<_AuthAttemptOutcome> future;
    future = _refreshAccessTokenOnce(targetUid).whenComplete(() {
      if (identical(_refreshOutcomeFuture, future)) {
        _refreshOutcomeFuture = null;
      }
    });
    _refreshOutcomeFuture = future;
    return future;
  }

  Future<_AuthAttemptOutcome> _refreshAccessTokenOnce(int uid) async {
    _lastRefreshWasNetworkError = false;
    final refreshToken = _refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      return _AuthAttemptOutcome.authFailed;
    }
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (_refreshExpiresAt != null && _refreshExpiresAt! <= now) {
      return _AuthAttemptOutcome.authFailed;
    }
    final epoch = _sessionEpoch;
    try {
      final refresh = await TfApiClient.instance.refreshSession(refreshToken);
      if (epoch != _sessionEpoch) {
        // 刷新期间已登出/换账号：不要把新 token 写回旧会话。
        talker.info('AuthState.refreshAccessToken: session changed, dropped.');
        return _AuthAttemptOutcome.authFailed;
      }
      if (refresh.isNetworkFailure) {
        _lastRefreshWasNetworkError = true;
        _pendingSessionEndReason = SessionEndReason.none;
        talker.warning('AuthState.refreshAccessToken: network unavailable');
        return _AuthAttemptOutcome.networkError;
      }
      if (refresh.isRejected) {
        final rejectedReason = refresh.isSessionReplaced
            ? SessionEndReason.replacedByLimit
            : refresh.isSessionRevoked
            ? SessionEndReason.revokedByDevice
            : refresh.isSessionTerminated
            ? SessionEndReason.terminatedByAdmin
            : SessionEndReason.expired;
        if (rejectedReason == SessionEndReason.expired) {
          if (_pendingSessionEndReason == SessionEndReason.none) {
            _pendingSessionEndReason = SessionEndReason.expired;
          }
        } else {
          _pendingSessionEndReason = rejectedReason;
        }
        return _AuthAttemptOutcome.authFailed;
      }
      final result = refresh.result;
      if (result == null || result.token == null) {
        return _AuthAttemptOutcome.authFailed;
      }
      final applied = await _applyTokenResult(result, uid: uid);
      if (applied) _pendingSessionEndReason = SessionEndReason.none;
      return applied
          ? _AuthAttemptOutcome.success
          : _AuthAttemptOutcome.authFailed;
    } catch (e) {
      _lastRefreshWasNetworkError = true;
      _pendingSessionEndReason = SessionEndReason.none;
      talker.error('AuthState.refreshAccessToken failed', e);
      return _AuthAttemptOutcome.networkError;
    }
  }

  /// 写回内存与本地存储
  Future<bool> _applyTokenResult(TfLoginResult result, {int? uid}) async {
    final token = result.token;
    final targetUid = uid ?? _uid;
    if (token == null || targetUid == null) return false;
    _token = token;
    _tokenExpiresAt = result.expiresAt;
    _refreshToken = result.refreshToken ?? _refreshToken;
    _refreshExpiresAt = result.refreshExpiresAt ?? _refreshExpiresAt;
    TfApiClient.instance.setAuthContext(token: _token);
    final prefs = await SharedPreferences.getInstance();
    await _persistCredentials(
      prefs,
      uid: targetUid,
      username: _rememberedUsername ?? _currentUser?.username ?? '',
    );
    return true;
  }

  Future<void> logout() async {
    // 停止 token 自动刷新
    TokenRefreshManager.instance.stop();
    _sessionEpoch++;
    // 先快照当前 token 并请求服务器吊销
    final currentToken = _token;
    if (currentToken != null) {
      unawaited(TfApiClient.instance.logoutCurrentToken(currentToken));
    }
    _uid = null;
    _token = null;
    _tokenExpiresAt = null;
    _refreshToken = null;
    _refreshExpiresAt = null;
    _currentUser = null;
    _rememberedUid = null;
    _rememberedUsername = null;
    _savedSessionRestoreStatus = SavedSessionRestoreStatus.idle;
    _restoreFailureReason = RestoreFailureReason.none;
    TfApiClient.instance.setAuthContext(token: null);
    _notifySessionChanged();
    LocalMessageStore.instance.clearScope();
    // 释放多开
    await MultiInstanceGuard.instance.release();
    final prefs = await SharedPreferences.getInstance();
    await _clearStorage(prefs);
  }

  Future<void> refreshProfile() async {
    if (_uid == null) return;
    try {
      // 本人资料走鉴权端点（access token）
      final profile =
          await TfApiClient.instance.getSelfProfile(
            avatarVersion: _avatarVersion,
          ) ??
          await TfApiClient.instance.getUserByUid(
            _uid!,
            avatarVersion: _avatarVersion,
          );
      if (profile != null) {
        _currentUser = profile;
        notifyListeners();
      }
    } catch (e) {
      talker.error('AuthState.refreshProfile failed', e);
    }
  }

  void bumpAvatarVersion() {
    _avatarVersion++;
  }

  Future<void> _forgetSavedSession() async {
    _rememberedUid = null;
    _rememberedUsername = null;
    final prefs = await SharedPreferences.getInstance();
    await _clearStorage(prefs);
  }

  Future<void> _clearStorage(SharedPreferences prefs) async {
    for (final key in const [
      _kTokenKey,
      _kRefreshTokenKey,
      _kLegacyPasswordKey,
    ]) {
      await SecureCredentials.instance.delete(key);
    }
    await prefs.remove('auth_uid');
    await prefs.remove('auth_username');
    await prefs.remove(_kLegacyPasswordKey);
    await prefs.remove(_kTokenKey);
    await prefs.remove(_kTokenExpiresAtKey);
    await prefs.remove(_kRefreshTokenKey);
    await prefs.remove(_kRefreshExpiresAtKey);
  }

  /// FORK YOU localStorage
  Future<bool> _persistString(
    SharedPreferences prefs,
    String key,
    String value,
  ) async {
    try {
      await prefs.setString(key, value);
      return true;
    } catch (e) {
      talker.warning('AuthState: 写入 $key 失败，清理本地消息缓存后重试（$e）Well, user wont see this');
    }
    try {
      await LocalMessageStore.instance.emergencyTrimForQuota();
      await prefs.setString(key, value);
      return true;
    } catch (e) {
      talker.error('AuthState: 写入 $key 仍然boom $e');
      return false;
    }
  }

  Future<void> _persistCredentials(
    SharedPreferences prefs, {
    required int uid,
    required String username,
  }) async {
    await prefs.setInt('auth_uid', uid);
    await prefs.setString('auth_username', username);
    final hasSecure = await SecureCredentials.instance.probe();
    if (_token != null) {
      await _writeSecret(prefs, hasSecure, _kTokenKey, _token!);
      if (_tokenExpiresAt != null) {
        await prefs.setInt(_kTokenExpiresAtKey, _tokenExpiresAt!);
      } else {
        await prefs.remove(_kTokenExpiresAtKey);
      }
      if (_refreshToken != null && _refreshToken!.isNotEmpty) {
        await _writeSecret(prefs, hasSecure, _kRefreshTokenKey, _refreshToken!);
        if (_refreshExpiresAt != null) {
          await prefs.setInt(_kRefreshExpiresAtKey, _refreshExpiresAt!);
        } else {
          await prefs.remove(_kRefreshExpiresAtKey);
        }
      } else {
        await _deleteSecret(prefs, hasSecure, _kRefreshTokenKey);
        await prefs.remove(_kRefreshExpiresAtKey);
      }
    } else {
      await _deleteSecret(prefs, hasSecure, _kTokenKey);
      await prefs.remove(_kTokenExpiresAtKey);
      await _deleteSecret(prefs, hasSecure, _kRefreshTokenKey);
      await prefs.remove(_kRefreshExpiresAtKey);
    }
    // 旧版密码存储已废弃，持久化时顺手清理
    await _deleteSecret(prefs, hasSecure, _kLegacyPasswordKey);
  }

  /// 敏感字段：安全存储可用就写安全存储，并在 prefs 里删掉同名键。
  Future<void> _writeSecret(
    SharedPreferences prefs,
    bool hasSecure,
    String key,
    String value,
  ) async {
    if (hasSecure && await SecureCredentials.instance.write(key, value)) {
      await prefs.remove(key);
      return;
    }
    talker.warning(
      'AuthState: $key stored in SharedPreferences ('
      '${hasSecure ? 'secure storage write failed' : 'secure storage unavailable'})',
    );
    await _persistString(prefs, key, value);
  }

  Future<void> _deleteSecret(
    SharedPreferences prefs,
    bool hasSecure,
    String key,
  ) async {
    if (hasSecure) await SecureCredentials.instance.delete(key);
    await prefs.remove(key);
  }
}

enum _AuthAttemptOutcome { success, authFailed, networkError }
