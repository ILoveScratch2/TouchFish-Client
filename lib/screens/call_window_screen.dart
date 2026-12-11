import 'dart:async';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:window_manager/window_manager.dart';

import '../constants/app_constants.dart';
import '../l10n/app_localizations.dart';
import '../services/call_window_bridge.dart';
import '../services/call_window_channel.dart';
import '../services/rtc_peer.dart';
import '../theme/app_theme.dart';
import '../theme/seed_paper.dart';
import '../utils/talker.dart';
import 'call_screen.dart';

/// 独立通话窗口（第二个 Flutter 引擎）的根组件。
///
/// 这个引擎里没有路由、没有登录态、没有聊天数据，只有一块媒体画面和几个按钮：
/// 通话状态由主引擎通过 `toWindow` 推过来，按钮通过 `toHost` 转给主引擎的
/// `CallService`（唯一状态源，免得两边各记一份状态互相打架）。
class CallWindowApp extends StatefulWidget {
  const CallWindowApp({super.key, required this.arguments});

  final CallWindowArguments arguments;

  @override
  State<CallWindowApp> createState() => _CallWindowAppState();
}

class _CallWindowAppState extends State<CallWindowApp> {
  late final CallWindowBridge _bridge =
      CallWindowBridge(channel: const DesktopCallWindowChannel())
        ..onSnapshotChanged = _rebuild
        ..onPeerChanged = _rebuild;

  @override
  void initState() {
    super.initState();
    unawaited(_attach());
  }

  @override
  void dispose() {
    unawaited(_bridge.dispose());
    super.dispose();
  }

  Future<void> _attach() async {
    try {
      await _bridge.attach();
    } catch (error, stackTrace) {
      talker.error(
        'Failed to attach the call window channel',
        error,
        stackTrace,
      );
    }
    await _bridge.announceReady();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  Future<void> _closeWindow() async {
    await _bridge.notifyClosed();
    try {
      await windowManager.close();
    } catch (error) {
      // window_manager 在子引擎里失灵的话别的都还能用，关窗口不行：
      // 至少别把已经挂断的通话窗口赖在屏幕上。用户还能点标题栏的叉。
      talker.warning('Failed to close the call window: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final arguments = widget.arguments;
    final brightness = arguments.darkMode ? Brightness.dark : Brightness.light;
    final seedColor = Color(arguments.seedColor);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('zh'), Locale('och')],
      locale: Locale(arguments.locale),
      theme: TFTheme.build(
        scheme: tfSeedPaper(
          ColorScheme.fromSeed(seedColor: seedColor, brightness: brightness),
          seedColor,
          brightness,
        ),
        fontFamily: arguments.fontFamily,
        cardOpacity: 1,
        transparentSurfaces: false,
      ),
      home: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(child: CallView(data: _viewData())),
      ),
    );
  }

  CallViewData _viewData() {
    final snapshot = _bridge.snapshot;
    final peer = _bridge.peer;
    return CallViewData(
      state: _stateFrom(snapshot['state']),
      peerUid: snapshot['peerUid'] is int ? snapshot['peerUid'] as int : null,
      peerName: snapshot['peerName'] as String? ?? '',
      avatarUrl: snapshot['avatarUrl'] as String?,
      endReason: _endReasonFrom(snapshot['endReason']),
      connectedAt: snapshot['connectedAt'] is int
          ? DateTime.fromMillisecondsSinceEpoch(snapshot['connectedAt'] as int)
          : null,
      micEnabled: snapshot['micEnabled'] as bool? ?? true,
      cameraEnabled: snapshot['cameraEnabled'] as bool? ?? true,
      localVideo: peer.localVideo,
      remoteVideo: peer.remoteVideo,
      onAccept: () => unawaited(_bridge.sendAction('accept')),
      onDecline: () => unawaited(_bridge.sendAction('decline')),
      onHangup: () => unawaited(_bridge.sendAction('hangup')),
      onToggleMute: () => unawaited(_bridge.sendAction('toggleMute')),
      onToggleCamera: () => unawaited(_bridge.sendAction('toggleCamera')),
      onSwitchCamera: peer.hasPeer
          ? () => showCallCameraPicker(
              context,
              listCameras: peer.listCameras,
              switchCamera: peer.switchCamera,
            )
          : null,
      onRetry: () => unawaited(_bridge.sendAction('retry')),
      onClose: () => unawaited(_closeWindow()),
    );
  }
}

RtcCallState _stateFrom(Object? name) {
  for (final state in RtcCallState.values) {
    if (state.name == name) return state;
  }
  return RtcCallState.idle;
}

RtcCallEndReason? _endReasonFrom(Object? name) {
  for (final reason in RtcCallEndReason.values) {
    if (reason.name == name) return reason;
  }
  return null;
}

/// 独立通话窗口的窗口属性。
///
/// 默认开得小一点：通话窗口不该抢走整个屏幕，聊天还得在后面继续看。
/// 最小尺寸钉在 260x300——再小接听 / 拒接按钮就挤没了。
Future<void> setupCallWindow() async {
  const options = WindowOptions(
    size: Size(360, 480),
    minimumSize: Size(260, 300),
    center: true,
    backgroundColor: Colors.black,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.normal,
    title: AppConstants.appName,
  );
  try {
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  } catch (error, stackTrace) {
    // 窗口是 `hiddenAtLaunch` 开的：window_manager 要是没在子引擎里挂上，
    // 这里不兜底就只剩一个永远不出现的通话窗口（主引擎还以为通话正常）。
    // 尺寸和焦点丢了可以忍，窗口不出现不行。
    talker.error('Failed to set up the call window', error, stackTrace);
    try {
      final controller = await WindowController.fromCurrentEngine();
      await controller.show();
    } catch (fallbackError) {
      talker.error('Failed to show the call window', fallbackError);
    }
  }
}
