import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import '../services/call_service.dart';
import '../services/chat_data_service.dart';
import '../services/rtc_peer.dart';
import '../services/snackbar_service.dart';
import '../theme/tokens.dart';
import '../utils/call_presentation.dart';
import '../utils/format.dart';
import '../utils/talker.dart';
import 'account/profile_picture.dart';
import 'snackbar_overlay.dart';

const String _kPanelPositionKey = 'callPanelPosition';
const String _kPanelSizeKey = 'callPanelSize';

const Size _kPanelDefaultSize = Size(320, 420);
const Size _kPanelMinSize = Size(220, 200);
const Size _kPanelMaxSize = Size(720, 720);

/// 通话浮动面板
class CallFloatingPanel extends StatefulWidget {
  const CallFloatingPanel({super.key});

  @override
  State<CallFloatingPanel> createState() => _CallFloatingPanelState();
}

class _CallFloatingPanelState extends State<CallFloatingPanel> {
  Offset? _position;
  Size _size = _kPanelDefaultSize;
  bool _minimized = false;

  /// 本次通话是否由面板接管
  bool _engaged = false;
  RtcCallState _lastState = RtcCallState.idle;

  String _peerNameCache = '';
  String? _peerAvatarCache;

  Timer? _autoDismiss;

  // 面板内的摄像头选择器
  bool _pickerOpen = false;
  bool _pickerLoading = false;
  String? _pickerError;
  List<RtcCameraDevice> _cameras = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_restoreLayout());
  }

  @override
  void dispose() {
    _autoDismiss?.cancel();
    super.dispose();
  }

  Future<void> _restoreLayout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final pos = _parseOffset(prefs.getString(_kPanelPositionKey));
      final size = _parseSize(prefs.getString(_kPanelSizeKey));
      if (!mounted || (pos == null && size == null)) return;
      setState(() {
        if (pos != null) _position = pos;
        if (size != null) _size = size;
      });
    } catch (error) {
      talker.debug('Failed to restore the call panel layout: $error');
    }
  }

  Offset? _parseOffset(String? raw) {
    if (raw == null) return null;
    final parts = raw.split(',');
    if (parts.length != 2) return null;
    final dx = double.tryParse(parts[0].trim());
    final dy = double.tryParse(parts[1].trim());
    if (dx == null || dy == null) return null;
    return Offset(dx, dy);
  }

  Size? _parseSize(String? raw) {
    if (raw == null) return null;
    final parts = raw.split(',');
    if (parts.length != 2) return null;
    final w = double.tryParse(parts[0].trim());
    final h = double.tryParse(parts[1].trim());
    if (w == null || h == null) return null;
    return Size(
      w.clamp(_kPanelMinSize.width, _kPanelMaxSize.width).toDouble(),
      h.clamp(_kPanelMinSize.height, _kPanelMaxSize.height).toDouble(),
    );
  }

  Future<void> _persistLayout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final pos = _position;
      if (pos != null) {
        await prefs.setString(
          _kPanelPositionKey,
          '${pos.dx.round()},${pos.dy.round()}',
        );
      }
      await prefs.setString(
        _kPanelSizeKey,
        '${_size.width.round()},${_size.height.round()}',
      );
    } catch (error) {
      talker.debug('Failed to persist the call panel layout: $error');
    }
  }

  /// 通话结束后
  void _syncAutoDismiss(RtcCallState state) {
    if (state == RtcCallState.ended) {
      _autoDismiss ??= Timer(const Duration(seconds: 4), () {
        if (!mounted) return;
        CallService.instance.resetFinishedCall();
      });
    } else if (state != RtcCallState.failed) {
      _autoDismiss?.cancel();
      _autoDismiss = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CallService.instance,
      builder: (context, _) {
        final service = CallService.instance;
        final state = service.state;

        if (_lastState == RtcCallState.idle && state != RtcCallState.idle) {
          _engaged = useFloatingCallPanel;
        }
        _lastState = state;
        if (state == RtcCallState.idle) {
          _engaged = false;
          return const SizedBox.shrink();
        }
        // 来电阶段只出现邀请弹层
        if (state == RtcCallState.incoming) {
          return const SizedBox.shrink();
        }
        if (!_engaged) return const SizedBox.shrink();

        _syncAutoDismiss(state);
        final minimized = _minimized && state != RtcCallState.incoming;

        return LayoutBuilder(
          builder: (context, constraints) {
            final bounds = Size(
              constraints.maxWidth.isFinite ? constraints.maxWidth : 1280,
              constraints.maxHeight.isFinite ? constraints.maxHeight : 800,
            );
            if (minimized) return _buildPill(context, service, bounds);
            return _buildCard(context, service, bounds, state);
          },
        );
      },
    );
  }

  Widget _buildCard(
    BuildContext context,
    CallService service,
    Size bounds,
    RtcCallState state,
  ) {
    final size = Size(
      _size.width.clamp(_kPanelMinSize.width, bounds.width).toDouble(),
      _size.height.clamp(_kPanelMinSize.height, bounds.height).toDouble(),
    );
    final position = _resolvePosition(bounds, size);

    return Stack(
      children: [
        Positioned(
          left: position.dx,
          top: position.dy,
          width: size.width,
          height: size.height,
          child: Material(
            elevation: 12,
            borderRadius: BorderRadius.circular(TFRadius.md),
            clipBehavior: Clip.antiAlias,
            color: const Color(0xFF0E1117),
            child: Stack(
              children: [
                TouchFishSnackbarOverlay(
                  child: Column(
                    children: [
                      _PanelHeader(
                        title: _peerName(service),
                        duration: state == RtcCallState.connected
                            ? service.connectedAt
                            : null,
                        onDrag: (delta) => _moveBy(delta, bounds, size),
                        onMinimize: () => setState(() => _minimized = true),
                        onHangup: _hangup,
                      ),
                      Expanded(child: _buildBody(context, service, state)),
                      if (state == RtcCallState.incoming)
                        _buildIncomingActions(context, service)
                      else if (state == RtcCallState.outgoing ||
                          state == RtcCallState.connecting ||
                          state == RtcCallState.connected)
                        _buildControls(context, service)
                      else
                        _buildEndedActions(context, service, state),
                    ],
                  ),
                ),
                if (_pickerOpen) _buildPicker(context),
                // 缩放柄放在卡片内部，避免 Positioned 越界触发溢出提示
                Positioned(
                  right: 0,
                  bottom: 0,
                  width: 22,
                  height: 22,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanUpdate: (details) => _resizeBy(details.delta, bounds),
                    onPanEnd: (_) => unawaited(_persistLayout()),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.resizeUpLeftDownRight,
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            Icons.open_in_full_rounded,
                            size: 12,
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 面板内的摄像头选择器
  Widget _buildPicker(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.72),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: () => setState(() => _pickerOpen = false),
                icon: const Icon(Icons.close_rounded, color: Colors.white70),
                visualDensity: VisualDensity.compact,
              ),
            ),
            Expanded(
              child: _pickerLoading
                  ? const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : _pickerError != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          _pickerError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      itemCount: _cameras.length,
                      itemBuilder: (context, index) {
                        final camera = _cameras[index];
                        return ListTile(
                          dense: true,
                          visualDensity: VisualDensity.compact,
                          leading: const Icon(
                            Icons.videocam_outlined,
                            color: Colors.white70,
                            size: 18,
                          ),
                          title: Text(
                            camera.label.isEmpty
                                ? l10n.callCameraLabel(index + 1)
                                : camera.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                          onTap: () => _pickCamera(camera),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPicker() async {
    setState(() {
      _pickerOpen = true;
      _pickerLoading = true;
      _pickerError = null;
      _cameras = const [];
    });
    try {
      final cameras = await CallService.instance.listCameras();
      if (!mounted) return;
      setState(() {
        _cameras = cameras;
        _pickerLoading = false;
        if (cameras.isEmpty) {
          _pickerError = AppLocalizations.of(context)?.callNoAvailableCameras;
        }
      });
    } catch (error, stackTrace) {
      talker.error('Failed to list cameras', error, stackTrace);
      if (!mounted) return;
      setState(() {
        _pickerLoading = false;
        _pickerError = AppLocalizations.of(context)?.callCameraListFailed;
      });
    }
  }

  Future<void> _pickCamera(RtcCameraDevice camera) async {
    setState(() => _pickerOpen = false);
    try {
      await CallService.instance.switchCamera(camera.id);
    } catch (error, stackTrace) {
      talker.error('Failed to switch camera', error, stackTrace);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      if (l10n != null) {
        TouchFishSnackbarService.instance.show(
          callCameraSwitchFailureText(l10n, error),
        );
      }
    }
  }

  Widget _buildPill(BuildContext context, CallService service, Size bounds) {
    const size = Size(232, 56);
    final position = _resolvePosition(bounds, size);
    return Stack(
      children: [
        Positioned(
          left: position.dx,
          top: position.dy,
          width: size.width,
          height: size.height,
          child: Material(
            elevation: 10,
            borderRadius: BorderRadius.circular(TFRadius.pill),
            color: const Color(0xFF171A20),
            child: InkWell(
              borderRadius: BorderRadius.circular(TFRadius.pill),
              onTap: () => setState(() => _minimized = false),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    ProfilePictureWidget(
                      avatarUrl: _peerAvatar(service),
                      radius: 14,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _peerName(service),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    _MiniAction(
                      icon: Icons.call_end_rounded,
                      tint: Colors.redAccent,
                      onPressed: _hangup,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(
    BuildContext context,
    CallService service,
    RtcCallState state,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (state == RtcCallState.incoming) {
      return _PanelStage(
        name: _peerName(service),
        avatarUrl: _peerAvatar(service),
        label: l10n.callIncoming,
      );
    }
    // 已结束 / 失败
    if (state == RtcCallState.ended || state == RtcCallState.failed) {
      return _PanelStage(
        name: _peerName(service),
        avatarUrl: _peerAvatar(service),
        label: _endReasonText(l10n, service.endReason),
      );
    }
    final remote = service.remoteVideo;
    final local = service.localVideo;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (remote != null)
          remote
        else
          _PanelStage(
            name: _peerName(service),
            avatarUrl: _peerAvatar(service),
            label: switch (state) {
              RtcCallState.outgoing => l10n.callCalling,
              RtcCallState.connecting => l10n.callConnecting,
              // 已连接却没画面：这才是"等待对方画面"该出现的时候
              _ => l10n.callWaitingForPeer,
            },
          ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black54],
              stops: [0.55, 1],
            ),
          ),
        ),
        if (local != null)
          Positioned(
            top: 8,
            right: 8,
            width: 84,
            height: 112,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white24),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: local,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildIncomingActions(BuildContext context, CallService service) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _RoundAction(
            icon: Icons.call_end_rounded,
            label: l10n.callDecline,
            tint: Colors.redAccent,
            onPressed: () => CallService.instance.declineCall(),
          ),
          const SizedBox(width: 32),
          _RoundAction(
            icon: Icons.videocam_rounded,
            label: l10n.callAccept,
            tint: Colors.greenAccent,
            onPressed: () => unawaited(CallService.instance.acceptCall()),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(BuildContext context, CallService service) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _RoundAction(
            icon: service.micEnabled ? Icons.mic_rounded : Icons.mic_off_rounded,
            label: service.micEnabled ? l10n.callMute : l10n.callUnmute,
            tint: service.micEnabled ? Colors.white : Colors.white70,
            onPressed: () => unawaited(service.toggleMute()),
          ),
          const SizedBox(width: 14),
          _RoundAction(
            icon: service.cameraEnabled
                ? Icons.videocam_rounded
                : Icons.videocam_off_rounded,
            label: service.cameraEnabled
                ? l10n.callCameraOff
                : l10n.callCameraOn,
            tint: service.cameraEnabled ? Colors.white : Colors.white70,
            onPressed: () => unawaited(service.toggleCamera()),
          ),
          const SizedBox(width: 14),
          _RoundAction(
            icon: Icons.flip_camera_ios_rounded,
            label: l10n.callSwitchCamera,
            tint: Colors.white,
            onPressed: () => unawaited(_openPicker()),
          ),
          const SizedBox(width: 14),
          _RoundAction(
            icon: Icons.call_end_rounded,
            label: l10n.callHangup,
            tint: Colors.redAccent,
            onPressed: _hangup,
          ),
        ],
      ),
    );
  }

  Widget _buildEndedActions(
    BuildContext context,
    CallService service,
    RtcCallState state,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (state == RtcCallState.failed)
            OutlinedButton.icon(
              onPressed: () => unawaited(service.retryCall()),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l10n.retry),
            ),
          if (state == RtcCallState.failed) const SizedBox(width: 10),
          FilledButton.icon(
            onPressed: () => service.resetFinishedCall(),
            icon: const Icon(Icons.close_rounded, size: 18),
            label: Text(l10n.callClose),
          ),
        ],
      ),
    );
  }

  void _hangup() {
    CallService.instance.hangup();
  }

  Offset _resolvePosition(Size bounds, Size size) {
    final maxLeft = (bounds.width - size.width).clamp(0.0, double.infinity);
    final maxTop = (bounds.height - size.height).clamp(0.0, double.infinity);
    final stored = _position;
    if (stored == null) {
      return Offset(
        (maxLeft - TFSpace.xl).clamp(0.0, maxLeft).toDouble(),
        (maxTop - TFSpace.xl).clamp(0.0, maxTop).toDouble(),
      );
    }
    return Offset(
      stored.dx.clamp(0.0, maxLeft).toDouble(),
      stored.dy.clamp(0.0, maxTop).toDouble(),
    );
  }

  void _moveBy(Offset delta, Size bounds, Size size) {
    final current = _resolvePosition(bounds, size);
    final maxLeft = (bounds.width - size.width).clamp(0.0, double.infinity);
    final maxTop = (bounds.height - size.height).clamp(0.0, double.infinity);
    setState(() {
      _position = Offset(
        (current.dx + delta.dx).clamp(0.0, maxLeft).toDouble(),
        (current.dy + delta.dy).clamp(0.0, maxTop).toDouble(),
      );
    });
  }

  void _resizeBy(Offset delta, Size bounds) {
    final maxWidth = bounds.width
        .clamp(_kPanelMinSize.width, _kPanelMaxSize.width)
        .toDouble();
    final maxHeight = bounds.height
        .clamp(_kPanelMinSize.height, _kPanelMaxSize.height)
        .toDouble();
    setState(() {
      _size = Size(
        (_size.width + delta.dx)
            .clamp(_kPanelMinSize.width, maxWidth)
            .toDouble(),
        (_size.height + delta.dy)
            .clamp(_kPanelMinSize.height, maxHeight)
            .toDouble(),
      );
    });
  }

  String _peerName(CallService service) {
    final uid = service.peerUid;
    if (uid == null) return _peerNameCache;
    _peerNameCache = ChatDataService.instance.displayNameForRoom(
      'U$uid',
      'UID $uid',
    );
    return _peerNameCache;
  }

  String? _peerAvatar(CallService service) {
    final uid = service.peerUid;
    if (uid == null) return _peerAvatarCache;
    _peerAvatarCache = ChatDataService.instance.getUser('U$uid')?.avatar;
    return _peerAvatarCache;
  }

  String _endReasonText(AppLocalizations l10n, RtcCallEndReason? reason) {
    return switch (reason) {
      null => l10n.callEnded,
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
      RtcCallEndReason.hangup => l10n.callEnded,
    };
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({
    required this.title,
    required this.duration,
    required this.onDrag,
    required this.onMinimize,
    required this.onHangup,
  });

  final String title;
  final DateTime? duration;
  final ValueChanged<Offset> onDrag;
  final VoidCallback onMinimize;
  final VoidCallback onHangup;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (details) => onDrag(details.delta),
      child: Container(
        height: 36,
        padding: const EdgeInsets.only(left: 6, right: 4),
        color: Colors.white.withValues(alpha: 0.06),
        child: Row(
          children: [
            const MouseRegion(
              cursor: SystemMouseCursors.move,
              child: Padding(
                padding: EdgeInsets.only(right: 6),
                child: Icon(
                  Icons.drag_indicator_rounded,
                  size: 16,
                  color: Colors.white54,
                ),
              ),
            ),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (duration != null)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: _ElapsedText(startedAt: duration!),
              ),
            _MiniAction(icon: Icons.remove_rounded, onPressed: onMinimize),
            _MiniAction(icon: Icons.close_rounded, onPressed: onHangup),
          ],
        ),
      ),
    );
  }
}

class _ElapsedText extends StatefulWidget {
  const _ElapsedText({required this.startedAt});

  final DateTime startedAt;

  @override
  State<_ElapsedText> createState() => _ElapsedTextState();
}

class _ElapsedTextState extends State<_ElapsedText> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      formatDuration(DateTime.now().difference(widget.startedAt)),
      style: const TextStyle(
        color: Colors.white70,
        fontSize: 12,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
    );
  }
}

class _PanelStage extends StatelessWidget {
  const _PanelStage({
    required this.name,
    required this.avatarUrl,
    required this.label,
  });

  final String name;
  final String? avatarUrl;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF0E1117),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ProfilePictureWidget(avatarUrl: avatarUrl, radius: 28),
                const SizedBox(height: 10),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 圆按钮
/// 面板在 Overlay 之外，Tooltip BOOMed
class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.tint,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color tint;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: tint.withValues(alpha: 0.22),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Icon(icon, color: tint, size: 20),
          ),
        ),
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.icon,
    required this.onPressed,
    this.tint = Colors.white70,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onPressed,
      radius: 16,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 16, color: tint),
      ),
    );
  }
}
