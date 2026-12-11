import 'dart:async';
import 'dart:io' show Platform;

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;

import '../models/app_state.dart';
import '../utils/talker.dart';
import 'call_service.dart';
import 'call_window_channel.dart';
import 'call_window_session.dart';
import 'chat_data_service.dart';
import 'rtc_peer.dart';

/// Windows 上把视频通话放进**独立的系统窗口**。
///
/// 这个窗口是第二个 Flutter 引擎（`desktop_multi_window`），和主窗口各有一套
/// 插件实例：`flutter_webrtc` 的 PeerConnection / 纹理 / 渲染器都在窗口那侧，
/// 所以画面能真正独立显示，主窗口该聊天就聊天。
///
/// 主引擎这边只负责：开窗、把通话状态推过去、把用户在窗口里点的按钮转成
/// `CallService` 的调用（见 [_handleAction]）。
class CallWindowService {
  CallWindowService._();

  static final CallWindowService instance = CallWindowService._();

  /// 目前仅 Windows：`desktop_multi_window` 的其它平台实现要么缺窗口子引擎，
  /// 要么移动端根本没有"多窗口"这回事。
  static bool get isSupported =>
      debugSupportsWindows ?? (!kIsWeb && Platform.isWindows);

  /// 测试注入：CI 跑在 Linux 上，`Platform.isWindows` 永远是 false。
  @visibleForTesting
  static bool? debugSupportsWindows;

  /// 测试注入：跳过真实窗口创建。
  @visibleForTesting
  Future<CallWindowChannel> Function()? debugChannelFactory;

  /// 测试注入：窗口启动参数（真实实现读 [AppState]）。
  @visibleForTesting
  CallWindowArguments Function()? debugBuildArguments;

  CallWindowSession? _session;
  Future<CallWindowSession>? _opening;
  CallService? _boundService;

  /// 我们自己开出来的那个通话窗口；用户点窗口右上角的叉时靠它感知。
  String? _windowId;
  StreamSubscription<void>? _windowWatch;
  bool _checkingWindow = false;

  /// 挂断后 `CallService.peerUid` 会被清空，但「通话已结束」界面还需要对方 uid
  int? _lastPeerUid;

  /// 当前通话是否已由独立窗口承载（此时主窗口不该再推通话页）。
  bool get ownsActiveCall => isSupported && _session != null;

  @visibleForTesting
  CallWindowSession? get debugSession => _session;

  /// 主引擎启动时调用一次：把媒体交给通话窗口，并跟随通话状态推快照。
  void bind({RtcPeerFactory? peerFactory}) {
    if (!isSupported) return;
    final service = CallService.instance;
    if (peerFactory != null) service.attachPeerFactory(peerFactory);
    if (identical(_boundService, service)) return;
    _boundService?.removeListener(_pushSnapshot);
    _boundService = service;
    service.addListener(_pushSnapshot);
  }

  @visibleForTesting
  void resetForTesting() {
    _boundService?.removeListener(_pushSnapshot);
    _boundService = null;
    final session = _session;
    _session = null;
    _opening = null;
    _lastPeerUid = null;
    unawaited(_windowWatch?.cancel());
    _windowWatch = null;
    _windowId = null;
    debugChannelFactory = null;
    debugBuildArguments = null;
    if (session != null) unawaited(session.dispose());
  }

  /// 来电 / 呼出时确保通话窗口存在。
  ///
  /// 返回 `false` 表示窗口不可用，调用方应退回主窗口的通话页。
  Future<bool> openForPeer(int peerUid) async {
    if (!isSupported) return false;
    _lastPeerUid = peerUid;
    try {
      await sessionForCall();
      return true;
    } catch (error, stackTrace) {
      talker.error('Failed to open the call window', error, stackTrace);
      return false;
    }
  }

  /// 取（必要时创建）通话窗口会话；窗口不可用时抛错。
  Future<CallWindowSession> sessionForCall() {
    final session = _session;
    if (session != null && !session.isClosed) return Future.value(session);
    final opening = _opening;
    if (opening != null) return opening;
    final future = _openSession();
    _opening = future;
    void clear() {
      if (identical(_opening, future)) _opening = null;
    }

    unawaited(future.then<void>((_) => clear(), onError: (_, _) => clear()));
    return future;
  }

  Future<CallWindowSession> _openSession() async {
    final channel = await _openChannel();
    final session = CallWindowSession(channel)
      ..onAction = _handleAction
      ..onReady = _pushSnapshot
      ..onClosed = _handleWindowClosed;
    await session.attach();
    _session = session;
    // 复用的窗口早报过到了，让它再报一次（新窗口回这一句是无害的）
    await session.requestReady();
    try {
      await session.waitReady();
    } catch (error, stackTrace) {
      _session = null;
      await session.dispose();
      talker.error('Call window did not become ready', error, stackTrace);
      rethrow;
    }
    _lastPeerUid = CallService.instance.peerUid ?? _lastPeerUid;
    _pushSnapshot();
    return session;
  }

  Future<CallWindowChannel> _openChannel() async {
    final factory = debugChannelFactory;
    if (factory != null) return factory();
    final arguments = (debugBuildArguments ?? _buildArguments)().encode();
    // 已经开着的通话窗口直接复用：反复启停第二个引擎既慢，又容易留下僵死通道
    for (final window in await WindowController.getAll()) {
      if (!CallWindowArguments.matches(window.arguments)) continue;
      try {
        await window.show();
      } catch (error) {
        talker.debug('Failed to show the existing call window: $error');
      }
      talker.debug('Reusing call window ${window.windowId}');
      _trackWindow(window.windowId);
      return const DesktopCallWindowChannel();
    }
    final window = await WindowController.create(
      WindowConfiguration(arguments: arguments, hiddenAtLaunch: true),
    );
    _trackWindow(window.windowId);
    return const DesktopCallWindowChannel();
  }

  /// 盯住通话窗口的生死。
  ///
  /// 用户直接点窗口右上角的叉时，子引擎不会留下任何遗言，只能靠插件广播的
  /// 「窗口列表变了」来发现——不然主引擎会以为通话还挂着，既不断开连接，
  /// 又再也没法显示界面（窗口都没了）。
  void _trackWindow(String windowId) {
    _windowId = windowId;
    _windowWatch ??= onWindowsChanged.listen(
      (_) => unawaited(_handleWindowsChanged()),
    );
  }

  Future<void> _handleWindowsChanged() async {
    final windowId = _windowId;
    final session = _session;
    if (windowId == null || session == null || _checkingWindow) return;
    _checkingWindow = true;
    try {
      final windows = await WindowController.getAll();
      if (windows.any((window) => window.windowId == windowId)) return;
    } catch (error) {
      talker.debug('Failed to inspect the call window list: $error');
      return;
    } finally {
      _checkingWindow = false;
    }
    if (!identical(_session, session)) return;
    talker.debug('Call window $windowId is gone; ending the call with it.');
    _handleWindowClosed();
  }

  CallWindowArguments _buildArguments() {
    final state = AppState.instance;
    final locale = state.locale?.languageCode ?? 'zh';
    return CallWindowArguments(
      // 通话窗口只有几条按钮文案，文言在窗口里用中文兜底
      locale: locale == 'och' ? 'zh' : locale,
      seedColor: state.themeColor.toARGB32(),
      darkMode: state.themeMode != ThemeMode.light,
      fontFamily: state.fontFamily,
    );
  }

  /// 通话窗口要显示的全部状态。
  @visibleForTesting
  Map<String, dynamic> buildSnapshot() {
    final service = CallService.instance;
    final peerUid = service.peerUid ?? _lastPeerUid;
    if (service.peerUid != null) _lastPeerUid = service.peerUid;
    final user = peerUid == null
        ? null
        : ChatDataService.instance.getUser('U$peerUid');
    return {
      'state': service.state.name,
      'peerUid': peerUid,
      'peerName': peerUid == null
          ? ''
          : ChatDataService.instance.displayNameForRoom(
              'U$peerUid',
              'UID $peerUid',
            ),
      'avatarUrl': user?.avatar,
      'micEnabled': service.micEnabled,
      'cameraEnabled': service.cameraEnabled,
      'connectedAt': service.connectedAt?.millisecondsSinceEpoch,
      'endReason': service.endReason?.name,
    };
  }

  void _pushSnapshot() {
    if (!isSupported) return;
    final session = _session;
    if (session == null || !session.isReady) return;
    unawaited(session.pushSnapshot(buildSnapshot()));
  }

  Future<Object?> _handleAction(
    String action,
    Map<String, dynamic> arguments,
  ) async {
    final service = CallService.instance;
    switch (action) {
      case 'accept':
        await service.acceptCall();
        return null;
      case 'decline':
        service.declineCall();
        return null;
      case 'hangup':
        service.hangup();
        return null;
      case 'toggleMute':
        await service.toggleMute();
        return null;
      case 'toggleCamera':
        await service.toggleCamera();
        return null;
      case 'retry':
        await service.retryCall();
        return null;
      case 'listCameras':
        final cameras = await service.listCameras();
        return [
          for (final camera in cameras)
            {'id': camera.id, 'label': camera.label},
        ];
      case 'switchCamera':
        final deviceId = arguments['deviceId'];
        if (deviceId is String) await service.switchCamera(deviceId);
        return null;
      case 'close':
        _handleWindowClosed();
        return null;
      default:
        talker.warning('Unknown call window action: $action');
        return null;
    }
  }

  /// 用户关掉了通话窗口：正在通话就挂断，然后把这个会话彻底丢掉。
  void _handleWindowClosed() {
    final session = _session;
    _session = null;
    _windowId = null;
    final service = CallService.instance;
    final state = service.state;
    if (state != RtcCallState.idle &&
        state != RtcCallState.ended &&
        state != RtcCallState.failed) {
      service.hangup();
    }
    service.resetFinishedCall();
    if (session != null) unawaited(session.dispose());
  }
}
