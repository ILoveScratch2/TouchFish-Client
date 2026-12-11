import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/user_profile.dart';
import '../services/api/tf_api_client.dart';
import '../services/call_service.dart';
import '../services/call_window_service.dart';
import '../services/chat_data_service.dart';
import '../services/rtc_peer.dart';
import '../services/snackbar_service.dart';
import '../utils/format.dart';
import '../utils/talker.dart';
import '../widgets/account/profile_picture.dart';

/// 通话界面需要的全部状态。
///
/// 纯数据 + 回调：主窗口的通话页（[CallScreen]）和 Windows 的独立通话窗口
/// （另一个 Flutter 引擎）都用这一份 UI，避免两套界面各写一遍、各漏一个按钮。
class CallViewData {
  const CallViewData({
    required this.state,
    this.peerUid,
    this.peerName = '',
    this.avatarUrl,
    this.endReason,
    this.connectedAt,
    this.micEnabled = true,
    this.cameraEnabled = true,
    this.localVideo,
    this.remoteVideo,
    this.onAccept,
    this.onDecline,
    this.onHangup,
    this.onToggleMute,
    this.onToggleCamera,
    this.onSwitchCamera,
    this.onRetry,
    this.onClose,
  });

  final RtcCallState state;
  final int? peerUid;
  final String peerName;
  final String? avatarUrl;
  final RtcCallEndReason? endReason;
  final DateTime? connectedAt;
  final bool micEnabled;
  final bool cameraEnabled;
  final Widget? localVideo;
  final Widget? remoteVideo;

  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onHangup;
  final VoidCallback? onToggleMute;
  final VoidCallback? onToggleCamera;
  final VoidCallback? onSwitchCamera;
  final VoidCallback? onRetry;
  final VoidCallback? onClose;

  /// 界面上显示的名字：拿不到昵称就退回 UID，别显示空字符串。
  String get displayName {
    if (peerName.isNotEmpty) return peerName;
    final uid = peerUid;
    return uid == null ? '' : 'UID $uid';
  }
}

/// 视频通话路由页（非 Windows 平台使用；Windows 走独立通话窗口）。
class CallScreen extends StatefulWidget {
  final int peerUid;

  const CallScreen({super.key, required this.peerUid});

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  String? _routeCallId;
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    _routeCallId = CallService.instance.callId;
    _profile =
        ChatDataService.instance.getUser('U${widget.peerUid}') ??
        ChatDataService.instance.getUser(widget.peerUid.toString());
    if (_profile == null) _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await TfApiClient.instance.getUserByUid(widget.peerUid);
    if (!mounted || profile == null) return;
    ChatDataService.instance.cacheUserProfile(profile);
    setState(() => _profile = profile);
  }

  @override
  void dispose() {
    final service = CallService.instance;
    // 独立通话窗口接管时，主窗口这边没有通话页；万一有残留路由，
    // 关掉它也不能把正在进行的通话挂断。
    if (!CallWindowService.instance.ownsActiveCall &&
        _routeCallId != null &&
        service.callId == _routeCallId &&
        service.state != RtcCallState.idle &&
        service.state != RtcCallState.ended &&
        service.state != RtcCallState.failed) {
      service.hangup();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: ListenableBuilder(
        listenable: CallService.instance,
        builder: (context, child) {
          final service = CallService.instance;
          final isCurrentCall =
              service.peerUid == null || service.peerUid == widget.peerUid;

          if (isCurrentCall) _routeCallId = service.callId;
          if (!isCurrentCall) {
            return CallView(
              data: CallViewData(
                state: RtcCallState.idle,
                onClose: () => context.pop(),
              ),
            );
          }

          final profile = _profile;
          final name = profile == null
              ? 'UID ${widget.peerUid}'
              : ChatDataService.instance.displayNameForRoom(
                  'U${widget.peerUid}',
                  profile.username,
                );
          return CallView(
            data: CallViewData(
              state: service.state,
              peerUid: widget.peerUid,
              peerName: name,
              avatarUrl: profile?.avatar,
              endReason: service.endReason,
              connectedAt: service.connectedAt,
              micEnabled: service.micEnabled,
              cameraEnabled: service.cameraEnabled,
              localVideo: service.localVideo,
              remoteVideo: service.remoteVideo,
              onAccept: () => service.acceptCall(),
              onDecline: service.declineCall,
              onHangup: service.hangup,
              onToggleMute: () => service.toggleMute(),
              onToggleCamera: () => service.toggleCamera(),
              onSwitchCamera: () => showCallCameraPicker(
                context,
                listCameras: service.listCameras,
                switchCamera: service.switchCamera,
              ),
              onRetry: () => service.retryCall(),
              onClose: () {
                service.resetFinishedCall();
                if (context.mounted) context.pop();
              },
            ),
          );
        },
      ),
    );
  }
}

/// 通话 UI（不含 Scaffold）：按状态分发到各个页面。
class CallView extends StatelessWidget {
  final CallViewData data;

  const CallView({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return switch (data.state) {
      RtcCallState.incoming => _IncomingCallView(data: data),
      RtcCallState.outgoing ||
      RtcCallState.connecting ||
      RtcCallState.connected => _ActiveCallView(data: data),
      RtcCallState.ended || RtcCallState.failed => _EndedCallView(data: data),
      RtcCallState.idle => _NoCallPlaceholder(onClose: data.onClose),
    };
  }
}

/// 可滚但优先撑满：窗口比内容高就垂直居中，窗口比内容矮就允许滚动。
///
/// 独立通话窗口可以被拖到很小，这一层保证「接听 / 拒绝」永远点得到。
class _CenteredScrollable extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _CenteredScrollable({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: padding,
            child: Center(heightFactor: 1, child: child),
          ),
        ),
      ),
    );
  }
}

class _NoCallPlaceholder extends StatelessWidget {
  final VoidCallback? onClose;

  const _NoCallPlaceholder({required this.onClose});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _CenteredScrollable(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.videocam_off_outlined,
            color: Colors.white70,
            size: 56,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.callNoActiveCall,
            style: const TextStyle(color: Colors.white70),
          ),
          if (onClose != null) ...[
            const SizedBox(height: 20),
            FilledButton(onPressed: onClose, child: Text(l10n.callClose)),
          ],
        ],
      ),
    );
  }
}

class _IncomingCallView extends StatelessWidget {
  final CallViewData data;

  const _IncomingCallView({required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        // 窗口越矮，装饰性元素越先让位——按钮是唯一不能丢的东西
        final height = constraints.maxHeight;
        final compact = height < 380;
        final showAvatar = height >= 260;
        return _CenteredScrollable(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showAvatar) ...[
                ProfilePictureWidget(
                  avatarUrl: data.avatarUrl,
                  radius: compact ? 28 : 44,
                ),
                SizedBox(height: compact ? 10 : 20),
              ],
              Text(
                data.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 16 : 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.callIncoming,
                style: const TextStyle(color: Colors.white70),
              ),
              SizedBox(height: compact ? 14 : 40),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _RoundActionButton(
                    icon: Icons.call_end_rounded,
                    label: l10n.callDecline,
                    color: Colors.redAccent,
                    compact: compact,
                    onPressed: data.onDecline,
                  ),
                  SizedBox(width: compact ? 36 : 72),
                  _RoundActionButton(
                    icon: Icons.videocam_rounded,
                    label: l10n.callAccept,
                    color: Colors.greenAccent,
                    compact: compact,
                    onPressed: data.onAccept,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ActiveCallView extends StatelessWidget {
  final CallViewData data;

  const _ActiveCallView({required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final remote = data.remoteVideo;
    final local = data.localVideo;
    final Widget statusWidget = switch (data.state) {
      RtcCallState.outgoing => Text(
        l10n.callCalling,
        style: const TextStyle(color: Colors.white70),
      ),
      RtcCallState.connecting => Text(
        l10n.callConnecting,
        style: const TextStyle(color: Colors.white70),
      ),
      _ => _CallDurationText(startedAt: data.connectedAt),
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        // 窗口矮的时候先压顶部条和按钮，画面再挤也不能让按钮掉出可视区
        final compact = constraints.maxHeight < 360;
        final pipWidth = (constraints.maxWidth * 0.28).clamp(64.0, 112.0);
        return Stack(
          fit: StackFit.expand,
          children: [
            if (remote != null)
              remote
            else
              _RemoteCallFallback(
                name: data.displayName,
                avatarUrl: data.avatarUrl,
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black54, Colors.transparent, Colors.black87],
                  stops: [0, 0.42, 1],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(4, compact ? 0 : 4, 12, 0),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: data.onHangup,
                          icon: const Icon(Icons.arrow_back_rounded),
                          color: Colors.white,
                          visualDensity: compact
                              ? VisualDensity.compact
                              : VisualDensity.standard,
                          tooltip: l10n.callHangup,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                data.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              DefaultTextStyle.merge(
                                style: const TextStyle(fontSize: 13),
                                child: statusWidget,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: data.state != RtcCallState.connected && remote == null
                          ? Text(
                              l10n.callWaitingForPeer,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white70),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    padding: EdgeInsets.symmetric(vertical: compact ? 6 : 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.38),
                      borderRadius: BorderRadius.circular(compact ? 20 : 28),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: _CallControls(data: data, compact: compact),
                  ),
                  SizedBox(height: compact ? 6 : 16),
                ],
              ),
            ),
            if (local != null)
              Positioned(
                top: compact ? 40 : 92,
                right: compact ? 8 : 16,
                // 9:16
                child: SizedBox(
                  width: pipWidth,
                  height: pipWidth * 16 / 9,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFF171A20),
                      border: Border.all(color: Colors.white24),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: local,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// 通话时长
class _CallDurationText extends StatefulWidget {
  final DateTime? startedAt;

  const _CallDurationText({required this.startedAt});

  @override
  State<_CallDurationText> createState() => _CallDurationTextState();
}

class _CallDurationTextState extends State<_CallDurationText> {
  Timer? _ticker;

  void _start() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.startedAt != null) _start();
  }

  @override
  void didUpdateWidget(covariant _CallDurationText oldWidget) {
    super.didUpdateWidget(oldWidget);
    final running = _ticker != null;
    if (widget.startedAt != null && !running) {
      _start();
    } else if (widget.startedAt == null && running) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final startedAt = widget.startedAt;
    // 起点缺失
    if (startedAt == null) return const SizedBox.shrink();
    final elapsed = DateTime.now().difference(startedAt);
    return Text(
      formatDuration(elapsed),
      style: const TextStyle(
        color: Colors.white70,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
    );
  }
}

class _RemoteCallFallback extends StatelessWidget {
  final String name;
  final String? avatarUrl;

  const _RemoteCallFallback({required this.name, this.avatarUrl});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF0E1117),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ProfilePictureWidget(avatarUrl: avatarUrl, radius: 48),
                const SizedBox(height: 16),
                Text(
                  name,
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CallControls extends StatelessWidget {
  final CallViewData data;
  final bool compact;

  const _CallControls({required this.data, required this.compact});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onSwitchCamera = data.onSwitchCamera;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: compact ? 10 : 20,
      runSpacing: compact ? 6 : 12,
      children: [
        _RoundActionButton(
          icon: data.micEnabled ? Icons.mic_rounded : Icons.mic_off_rounded,
          label: data.micEnabled ? l10n.callMute : l10n.callUnmute,
          color: data.micEnabled ? Colors.white : Colors.white70,
          toggled: !data.micEnabled,
          compact: compact,
          onPressed: data.onToggleMute,
        ),
        _RoundActionButton(
          icon: data.cameraEnabled
              ? Icons.videocam_rounded
              : Icons.videocam_off_rounded,
          label: data.cameraEnabled ? l10n.callCameraOff : l10n.callCameraOn,
          color: data.cameraEnabled ? Colors.white : Colors.white70,
          toggled: !data.cameraEnabled,
          compact: compact,
          onPressed: data.onToggleCamera,
        ),
        if (onSwitchCamera != null)
          _RoundActionButton(
            icon: Icons.flip_camera_ios_rounded,
            label: l10n.callSwitchCamera,
            color: Colors.white,
            compact: compact,
            onPressed: onSwitchCamera,
          ),
        _RoundActionButton(
          icon: Icons.call_end_rounded,
          label: l10n.callHangup,
          color: Colors.redAccent,
          compact: compact,
          onPressed: data.onHangup,
        ),
      ],
    );
  }
}

/// 摄像头选择器。
///
/// 收成回调是为了让独立通话窗口也能用：那边的 PeerConnection 在窗口自己的引擎
/// 里，只有窗口知道有哪些摄像头。
Future<void> showCallCameraPicker(
  BuildContext context, {
  required Future<List<RtcCameraDevice>> Function() listCameras,
  required Future<void> Function(String deviceId) switchCamera,
}) async {
  List<RtcCameraDevice> cameras;
  final l10n = AppLocalizations.of(context)!;
  try {
    cameras = await listCameras();
  } catch (error, stack) {
    talker.error('Failed to list cameras', error, stack);
    if (context.mounted) {
      TouchFishSnackbarService.instance.show(l10n.callCameraListFailed);
    }
    return;
  }
  if (!context.mounted) return;
  if (cameras.isEmpty) {
    TouchFishSnackbarService.instance.show(l10n.callNoAvailableCameras);
    return;
  }
  final selected = await showModalBottomSheet<RtcCameraDevice>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: cameras.length,
        itemBuilder: (context, index) {
          final camera = cameras[index];
          return ListTile(
            leading: const Icon(Icons.videocam_outlined),
            title: Text(
              camera.label.isEmpty
                  ? l10n.callCameraLabel(index + 1)
                  : camera.label,
            ),
            onTap: () => Navigator.of(context).pop(camera),
          );
        },
      ),
    ),
  );
  if (selected == null) return;
  try {
    await switchCamera(selected.id);
  } catch (error, stack) {
    talker.error('Failed to switch camera', error, stack);
    if (context.mounted) {
      TouchFishSnackbarService.instance.show(l10n.callCameraSwitchFailed);
    }
  }
}

class _EndedCallView extends StatelessWidget {
  final CallViewData data;

  const _EndedCallView({required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reason = data.endReason;
    final text = reason == null ? l10n.callEnded : _reasonText(l10n, reason);
    return ColoredBox(
      color: const Color(0xFF0E1117),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = constraints.maxHeight;
          final compact = height < 380;
          final showBadge = height >= 240;
          return _CenteredScrollable(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showBadge) ...[
                  Container(
                    width: compact ? 64 : 112,
                    height: compact ? 64 : 112,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF252B35),
                    ),
                    child: Icon(
                      Icons.call_end_rounded,
                      color: Colors.white70,
                      size: compact ? 30 : 48,
                    ),
                  ),
                  SizedBox(height: compact ? 12 : 24),
                ],
                Text(
                  data.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 16 : 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
                SizedBox(height: compact ? 16 : 32),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: data.onRetry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l10n.retry),
                    ),
                    FilledButton.icon(
                      onPressed: data.onClose,
                      icon: const Icon(Icons.close_rounded),
                      label: Text(l10n.callClose),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _reasonText(AppLocalizations l10n, RtcCallEndReason reason) {
    return switch (reason) {
      RtcCallEndReason.hangup => l10n.callEnded,
      RtcCallEndReason.declined => l10n.callPeerDeclined,
      RtcCallEndReason.busy => l10n.callPeerBusy,
      RtcCallEndReason.noAnswer => l10n.callNoAnswer,
      RtcCallEndReason.offline => l10n.callPeerOffline,
      RtcCallEndReason.notFriends => l10n.callNotFriends,
      RtcCallEndReason.rateLimited => l10n.callServerLimited,
      RtcCallEndReason.invalidRequest => l10n.callInvalidRequest,
      RtcCallEndReason.connectFailed => l10n.callConnectFailed,
      RtcCallEndReason.mediaFailed => l10n.callMediaUnavailable,
      RtcCallEndReason.cancelled => l10n.callCancelled,
      RtcCallEndReason.error => l10n.callEndError,
    };
  }
}

class _RoundActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;
  final bool? toggled;

  /// 窗口很小时只留图标（语义标签 / Tooltip 仍在），保证按钮塞得下
  final bool compact;

  const _RoundActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
    this.toggled,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: toggled,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: color.withValues(alpha: 0.35),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPressed,
                child: Padding(
                  padding: EdgeInsets.all(compact ? 10 : 16),
                  child: Icon(icon, color: color, size: compact ? 22 : 28),
                ),
              ),
            ),
            if (!compact) ...[
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(color: Colors.white70)),
            ],
          ],
        ),
      ),
    );
  }
}
