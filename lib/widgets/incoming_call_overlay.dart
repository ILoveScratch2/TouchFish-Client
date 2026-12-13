import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/call_service.dart';
import '../services/chat_data_service.dart';
import '../services/rtc_peer.dart';
import '../theme/tokens.dart';
import '../utils/talker.dart';
import 'account/profile_picture.dart';

/// 来电邀请弹层
class IncomingCallOverlay extends StatefulWidget {
  const IncomingCallOverlay({super.key, this.onAccepted});

  /// 接听成功后通知
  final Future<void> Function(int peerUid)? onAccepted;

  @override
  State<IncomingCallOverlay> createState() => _IncomingCallOverlayState();
}

class _IncomingCallOverlayState extends State<IncomingCallOverlay> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CallService.instance,
      builder: (context, _) {
        final service = CallService.instance;
        if (service.state != RtcCallState.incoming) {
          _busy = false;
          return const SizedBox.shrink();
        }
        final uid = service.peerUid;
        if (uid == null) return const SizedBox.shrink();
        return _buildOverlay(context, uid);
      },
    );
  }

  Widget _buildOverlay(BuildContext context, int uid) {
    final l10n = AppLocalizations.of(context);
    final roomId = 'U$uid';
    final name =
        ChatDataService.instance.displayNameForRoom(
          roomId,
          l10n?.chatUserFallback('$uid') ?? 'UID $uid',
        );
    final avatar = ChatDataService.instance.getUser(roomId)?.avatar;

    return Stack(
      children: [
        // 半透明遮罩
        const ModalBarrier(dismissible: false, color: Colors.black54),
        Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: _Sheet(
              name: name,
              avatarUrl: avatar,
              title: l10n?.callInviteTitle ?? '',
              subtitle: l10n?.callInviteSubtitle ?? '',
              acceptLabel: l10n?.callAccept ?? '',
              ignoreLabel: l10n?.callIgnore ?? '',
              busy: _busy,
              onAccept: () => _accept(uid),
              onIgnore: _ignore,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _accept(int uid) async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await CallService.instance.acceptCall();
    if (!mounted) return;
    if (!ok) {
      setState(() => _busy = false);
      return;
    }
    try {
      await widget.onAccepted?.call(uid);
    } catch (error, stackTrace) {
      talker.error('Failed to open the call screen', error, stackTrace);
    }
  }

  void _ignore() {
    if (_busy) return;
    _busy = true;
    // 忽略即挂断
    CallService.instance.declineCall();
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.name,
    required this.avatarUrl,
    required this.title,
    required this.subtitle,
    required this.acceptLabel,
    required this.ignoreLabel,
    required this.busy,
    required this.onAccept,
    required this.onIgnore,
  });

  final String name;
  final String? avatarUrl;
  final String title;
  final String subtitle;
  final String acceptLabel;
  final String ignoreLabel;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onIgnore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        left: TFSpace.md,
        right: TFSpace.md,
        bottom: TFSpace.md + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Material(
        color: scheme.surfaceContainerHigh,
        elevation: 24,
        borderRadius: BorderRadius.circular(TFRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            TFSpace.lg,
            TFSpace.sm,
            TFSpace.lg,
            TFSpace.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: TFSpace.md),
                  decoration: BoxDecoration(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Center(
                child: ProfilePictureWidget(avatarUrl: avatarUrl, radius: 34),
              ),
              const SizedBox(height: TFSpace.md),
              Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.outline,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: TFSpace.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: busy ? null : onIgnore,
                      icon: const Icon(Icons.call_end_rounded, size: 18),
                      label: Text(ignoreLabel, maxLines: 1),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: scheme.error,
                        side: BorderSide(
                          color: scheme.error.withValues(alpha: 0.4),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: TFSpace.sm),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: busy ? null : onAccept,
                      icon: const Icon(Icons.videocam_rounded, size: 18),
                      label: Text(acceptLabel, maxLines: 1),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2FBF71),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
