import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data_saving_image.dart';
import 'optimized_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb, TargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import '../models/message_model.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import '../utils/failure_reason.dart';
import 'app_alert_dialog.dart';
import 'app_context_menu.dart';
import '../widgets/media/image_lightbox.dart';
import '../widgets/media/video_viewer.dart';
import '../widgets/media/audio_player.dart';
import '../widgets/media/voice_message_bubble.dart';
import '../widgets/markdown_renderer.dart';
import '../models/settings_service.dart';
import '../services/feature_flags.dart';
import '../utils/haptics.dart';
import 'package:exif/exif.dart';
import '../utils/message_text.dart';
import '../utils/sticker_syntax.dart';
import '../utils/talker.dart';
import '../models/file_attachment.dart';
import 'file_attachment_view.dart';
import '../services/api/tf_api_client.dart';
import '../services/auth_state.dart';
import '../services/chat_data_service.dart';
import '../services/file_download_service.dart';
import '../services/message_clipboard_service.dart';
import '../services/save_text_file.dart';
import '../services/snackbar_service.dart';
import '../providers/task/task_manager_provider.dart';
import '../models/file_task.dart';
import 'sheet_scaffold.dart';
import 'sticker_text_renderer.dart';
import 'message_swipeable_wrapper.dart';
import 'redirect_message_view.dart';
import 'chat/message_bubble_shape.dart';

final _stickerTestPattern = stickerTestPattern;

/// 仅 root
/// 查看已撤回消息的服务端原始记录
Future<void> _showRecalledOriginalDialog(
  BuildContext context,
  ChatMessage message,
) async {
  final uid = AuthState.instance.uid;
  final password = AuthState.instance.password;
  final mid = message.mid;
  final l10n = AppLocalizations.of(context)!;
  if (uid == null || mid == null) return;

  final original = await TfApiClient.instance.getRecalledOriginal(
    uid,
    password,
    mid,
  );
  if (!context.mounted) return;
  if (original == null) {
    TouchFishSnackbarService.instance.show(l10n.messageRecalledOriginalFailed);
    return;
  }

  final senderUid = original['sender_uid']?.toString() ?? '';
  final contentType = original['content_type']?.toString() ?? 'plain';
  final content = original['content']?.toString() ?? '';
  final String body;
  if (contentType == 'file') {
    final name = original['file_name']?.toString() ?? content;
    body = '$name\n$content';
  } else if (content.isEmpty) {
    body = l10n.messageRecalledOriginalNone;
  } else {
    body = content;
  }

  await showAppDialog<void>(
    context,
    builder: (dialogContext, pop) => AlertDialog(
      title: Text(l10n.messageRecalledOriginalTitle),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${l10n.messageRecalledOriginalSender}: $senderUid'),
            const SizedBox(height: 8),
            Text('${l10n.messageRecalledOriginalContent}:'),
            const SizedBox(height: 4),
            SelectableText(
              body,
              contextMenuBuilder: buildAppSelectableTextContextMenu,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => pop(),
          child: Text(MaterialLocalizations.of(dialogContext).closeButtonLabel),
        ),
      ],
    ),
  );
}

/// 消息动作类别
enum MessageActionKind {
  copy,
  saveAs,
  reply,
  forward,
  selectMultiple,
  pin,
  essence,
  recall,
  delete,
  viewOriginal,
  readers,
  edit,
}

/// 单条消息动作
class MessageAction {
  final MessageActionKind kind;
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onInvoke;

  const MessageAction({
    required this.kind,
    required this.icon,
    required this.label,
    required this.onInvoke,
    this.color,
  });
}

Future<void> _copyMessage(BuildContext context, ChatMessage message) async {
  final l10n = AppLocalizations.of(context)!;
  final hasMedia = message.media != null;
  final result = await MessageClipboardService.instance.copyMessage(
    message,
    l10n: l10n,
  );
  switch (result) {
    case MessageCopyResult.empty:
      return;
    case MessageCopyResult.files:
      TouchFishSnackbarService.instance.show(l10n.messageCopiedAsFile);
    case MessageCopyResult.text:
      TouchFishSnackbarService.instance.show(
        hasMedia ? l10n.messageCopyFileFallback : l10n.aboutCopiedToClipboard,
        type: hasMedia ? SnackbarType.warning : SnackbarType.info,
      );
    case MessageCopyResult.failed:
      TouchFishSnackbarService.instance.show(
        l10n.copyFailedText,
        type: SnackbarType.error,
      );
  }
}

bool _isRemoteMediaPath(String path) =>
    path.startsWith('http://') || path.startsWith('https://');

bool _canSaveMessageAsFile(ChatMessage message) {
  if (message.isDeleted) return false;
  if (message.type != MessageType.audio) return false;
  final media = message.media;
  if (media == null) return false;
  return media.bytes != null ||
      media.fileHash != null ||
      _isRemoteMediaPath(media.path);
}

String _safeSaveFileName(String raw) {
  final sanitized = raw
      .replaceAll(RegExp(r'[\x00-\x1f<>:"/\\|?*]'), '_')
      .trim();
  if (sanitized.isEmpty || RegExp(r'^\.+$').hasMatch(sanitized)) {
    return 'voice.m4a';
  }
  return sanitized;
}

String _mediaSaveFileName(ChatMessage message, MessageMedia media) {
  final existing = media.fileName?.trim();
  if (existing != null && existing.isNotEmpty) {
    return _safeSaveFileName(existing);
  }
  final mime = (media.mimeType ?? '').toLowerCase();
  final extension = switch (mime) {
    'audio/mpeg' => 'mp3',
    'audio/wav' || 'audio/x-wav' => 'wav',
    'audio/ogg' || 'audio/opus' => 'ogg',
    'audio/aac' => 'aac',
    _ => 'm4a',
  };
  final stamp = message.mid ?? message.timestamp.millisecondsSinceEpoch;
  return 'voice_$stamp.$extension';
}

Future<void> _saveMessageAsFile(
  BuildContext context,
  ChatMessage message,
) async {
  final l10n = AppLocalizations.of(context)!;
  final media = message.media;
  if (media == null) return;
  final fileName = _mediaSaveFileName(message, media);

  void reportFailure() {
    if (!context.mounted) return;
    TouchFishSnackbarService.instance.show(
      l10n.fileDownloadFailed,
      type: SnackbarType.error,
    );
  }

  try {
    // 本地已有字节
    final cached = media.bytes;
    if (cached != null) {
      final saved = await saveTextFile(fileName, Uint8List.fromList(cached));
      if (!context.mounted) return;
      if (saved == null) return; // 用户取消
      TouchFishSnackbarService.instance.show(
        kIsWeb ? l10n.fileDownloadStarted : l10n.fileDownloadSaved(saved),
      );
      return;
    }

    // 远端文件
    String? sourceUrl;
    if (_isRemoteMediaPath(media.path)) {
      sourceUrl = media.path;
    } else if (media.fileHash != null) {
      sourceUrl = await TfApiClient.instance.getFileUrl(media.fileHash!);
    }
    if (sourceUrl == null || sourceUrl.isEmpty) {
      reportFailure();
      return;
    }
    final result = await downloadFile(sourceUrl, fileName);
    if (!context.mounted) return;
    if (result.cancelled) return;
    if (!result.succeeded) {
      TouchFishSnackbarService.instance.show(
        fileDownloadErrorMessage(
          context,
          result,
          fallback: l10n.fileDownloadFailed,
        ),
        type: SnackbarType.error,
      );
      return;
    }
    TouchFishSnackbarService.instance.show(
      result.savedPath == null
          ? l10n.fileDownloadStarted
          : l10n.fileDownloadSaved(result.savedPath!),
    );
  } catch (e) {
    talker.error('save audio message failed', e);
    reportFailure();
  }
}

List<MessageAction> buildMessageActions(
  BuildContext context, {
  required ChatMessage message,
  required bool canRecall,
  required bool canPin,
  required bool canEssence,
  required bool essenceEnabled,
  required bool isPinned,
  required bool isEssence,
  ValueChanged<ChatMessage>? onReply,
  ValueChanged<ChatMessage>? onForward,
  ValueChanged<ChatMessage>? onRecall,
  ValueChanged<ChatMessage>? onDelete,
  VoidCallback? onPinToggle,
  VoidCallback? onEssenceToggle,
  VoidCallback? onEnterSelectionMode,
  VoidCallback? onShowReaders,
  ValueChanged<ChatMessage>? onEdit,
}) {
  final l10n = AppLocalizations.of(context)!;
  final colorScheme = Theme.of(context).colorScheme;
  final actionable = !message.isDeleted && message.mid != null;
  final isRoot = AuthState.instance.currentUser?.isRoot == true;

  return [
    // 撤回/删除后 text 只剩占位文案，复制过去没有意义。
    if (!message.isDeleted)
      MessageAction(
        kind: MessageActionKind.copy,
        icon: Symbols.content_copy,
        label: l10n.messageActionCopy,
        onInvoke: () => _copyMessage(context, message),
      ),
    if (_canSaveMessageAsFile(message))
      MessageAction(
        kind: MessageActionKind.saveAs,
        icon: Symbols.save,
        label: l10n.messageActionSaveAsFile,
        onInvoke: () => _saveMessageAsFile(context, message),
      ),
    if (actionable && onReply != null)
      MessageAction(
        kind: MessageActionKind.reply,
        icon: Symbols.reply,
        label: l10n.messageActionReply,
        onInvoke: () => onReply(message),
      ),
    if (actionable && onForward != null && FeatureFlags.instance.forward)
      MessageAction(
        kind: MessageActionKind.forward,
        icon: Symbols.forward,
        label: l10n.messageActionForward,
        onInvoke: () => onForward(message),
      ),
    if (actionable && onEnterSelectionMode != null)
      MessageAction(
        kind: MessageActionKind.selectMultiple,
        icon: Symbols.select_all,
        label: l10n.messageActionSelectMultiple,
        onInvoke: onEnterSelectionMode,
      ),
    if (onEdit != null &&
        actionable &&
        message.isMe &&
        message.contentType == 'plain')
      MessageAction(
        kind: MessageActionKind.edit,
        icon: Symbols.edit,
        label: l10n.messageActionEdit,
        onInvoke: () => onEdit(message),
      ),
    if (onShowReaders != null && actionable && message.isMe)
      MessageAction(
        kind: MessageActionKind.readers,
        icon: Symbols.groups,
        label: l10n.messageActionShowReaders,
        onInvoke: onShowReaders,
      ),
    if (canPin)
      MessageAction(
        kind: MessageActionKind.pin,
        icon: Symbols.push_pin,
        label: isPinned ? l10n.messageActionUnpin : l10n.messageActionPin,
        color: isPinned ? colorScheme.error : null,
        onInvoke: onPinToggle ?? () {},
      ),
    if (canEssence && essenceEnabled)
      MessageAction(
        kind: MessageActionKind.essence,
        icon: Symbols.auto_awesome,
        label: isEssence ? l10n.essenceRemove : l10n.essenceAdd,
        color: isEssence ? colorScheme.error : null,
        onInvoke: onEssenceToggle ?? () {},
      ),
    if (canRecall)
      MessageAction(
        kind: MessageActionKind.recall,
        icon: Symbols.delete,
        label: l10n.messageActionRecall,
        color: colorScheme.error,
        onInvoke: () => onRecall?.call(message),
      ),
    if (onDelete != null && !message.isDeleted)
      MessageAction(
        kind: MessageActionKind.delete,
        icon: Symbols.delete_forever,
        label: l10n.messageActionDelete,
        color: colorScheme.error,
        onInvoke: () => onDelete(message),
      ),
    if (message.isDeleted && isRoot && FeatureFlags.instance.recallMessage)
      MessageAction(
        kind: MessageActionKind.viewOriginal,
        icon: Symbols.history,
        label: l10n.messageActionViewOriginal,
        onInvoke: () => _showRecalledOriginalDialog(context, message),
      ),
  ];
}

/// 命中桌面 hover 菜单可呈现
const Set<MessageActionKind> _hoverActionKinds = {
  MessageActionKind.edit,
  MessageActionKind.reply,
  MessageActionKind.forward,
  MessageActionKind.readers,
  MessageActionKind.pin,
  MessageActionKind.essence,
  MessageActionKind.recall,
  MessageActionKind.delete,
};

/// 命中右键菜单可呈现
const Set<MessageActionKind> _desktopMenuKinds = {
  MessageActionKind.copy,
  MessageActionKind.saveAs,
  MessageActionKind.reply,
  MessageActionKind.forward,
  MessageActionKind.selectMultiple,
  MessageActionKind.recall,
  MessageActionKind.delete,
  MessageActionKind.pin,
  MessageActionKind.essence,
  MessageActionKind.readers,
  MessageActionKind.edit,
  MessageActionKind.viewOriginal,
};

/// 桌面 hover 菜单的按钮尺寸与分隔线占位
const double _hoverMenuButtonSize = 32;
const double _hoverMenuSeparatorWidth = 9;

double _hoverMenuWidth(List<MessageAction> actions) {
  var width = 0.0;
  for (var i = 0; i < actions.length; i++) {
    if (i > 0 && actions[i].kind != MessageActionKind.forward) {
      width += _hoverMenuSeparatorWidth;
    }
    width += _hoverMenuButtonSize;
  }
  return width;
}

class MessageBubble extends HookWidget {
  final ChatMessage message;
  final ValueChanged<ChatMessage>? onReply;
  final ValueChanged<ChatMessage>? onForward;
  final ValueChanged<ChatMessage>? onRecall;
  final ValueChanged<ChatMessage>? onDelete;
  final ValueChanged<int>? onQuoteTap;
  final bool showAvatar;
  final bool canRecall;
  final bool isPinned;
  final bool isEssence;
  final bool canPin;

  /// 是否允许精华操作
  final bool canEssence;
  final bool essenceEnabled;
  final VoidCallback? onPinToggle;
  final VoidCallback? onEssenceToggle;

  /// 群聊消息查看已读
  final VoidCallback? onShowReaders;

  /// 编辑自己发出的文本消息
  final ValueChanged<ChatMessage>? onEdit;

  /// 发送失败的消息
  final VoidCallback? onRetry;

  /// 已读回执
  final String? readReceiptLabel;

  /// 私聊已读回执对方头像
  final String? readReceiptAvatarUrl;

  /// 群聊已读读者
  final List<TfReadReceiptReader> readReceiptReaders;

  /// 当前聊天的图片条目
  final List<LightboxImageItem>? galleryItems;

  /// 本条消息画廊下标
  final int galleryIndex;
  final bool animateEntrance;

  final bool isSelectionMode;
  final VoidCallback? onEnterSelectionMode;

  /// 列表统一展示样式
  final String? displayStyle;

  const MessageBubble({
    super.key,
    required this.message,
    this.onReply,
    this.onForward,
    this.onRecall,
    this.onDelete,
    this.onQuoteTap,
    this.showAvatar = true,
    this.canRecall = false,
    this.isPinned = false,
    this.isEssence = false,
    this.canPin = false,
    this.canEssence = false,
    this.essenceEnabled = true,
    this.onPinToggle,
    this.onShowReaders,
    this.onEdit,
    this.onEssenceToggle,
    this.onRetry,
    this.readReceiptLabel,
    this.readReceiptAvatarUrl,
    this.readReceiptReaders = const [],
    this.galleryItems,
    this.galleryIndex = 0,
    this.animateEntrance = false,
    this.isSelectionMode = false,
    this.onEnterSelectionMode,
    this.displayStyle,
  });

  @override
  Widget build(BuildContext context) {
    // print("msg: $message, ispinned: $isPinned, isessence: $isEssence");
    final cachedBytes = useMemoized<Uint8List?>(() {
      final bytes = message.media?.bytes;
      if (bytes == null) return null;
      return bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    }, [message.media?.bytes]);

    final latest = useRef(this)..value = this;
    return useMemoized(
      () => _MessageBubbleContent(
        message: message,
        cachedBytes: cachedBytes,
        animateEntrance: animateEntrance,
        onReply: onReply == null ? null : (m) => latest.value.onReply?.call(m),
        onForward: onForward == null
            ? null
            : (m) => latest.value.onForward?.call(m),
        onRecall: onRecall == null
            ? null
            : (m) => latest.value.onRecall?.call(m),
        onDelete: onDelete == null
            ? null
            : (m) => latest.value.onDelete?.call(m),
        onQuoteTap: onQuoteTap == null
            ? null
            : (mid) => latest.value.onQuoteTap?.call(mid),
        showAvatar: showAvatar,
        canRecall: canRecall,
        isPinned: isPinned,
        isEssence: isEssence,
        canPin: canPin,
        canEssence: canEssence,
        essenceEnabled: essenceEnabled,
        onPinToggle: onPinToggle == null
            ? null
            : () => latest.value.onPinToggle?.call(),
        onEssenceToggle: onEssenceToggle == null
            ? null
            : () => latest.value.onEssenceToggle?.call(),
        onShowReaders: onShowReaders == null
            ? null
            : () => latest.value.onShowReaders?.call(),
        onEdit: onEdit == null
            ? null
            : (m) => latest.value.onEdit?.call(m),
        onRetry: onRetry == null ? null : () => latest.value.onRetry?.call(),
        readReceiptLabel: readReceiptLabel,
        readReceiptAvatarUrl: readReceiptAvatarUrl,
        readReceiptReaders: readReceiptReaders,
        galleryItems: galleryItems,
        galleryIndex: galleryIndex,
        isSelectionMode: isSelectionMode,
        onEnterSelectionMode: onEnterSelectionMode == null
            ? null
            : () => latest.value.onEnterSelectionMode?.call(),
        displayStyle: displayStyle,
      ),
      [
        message,
        cachedBytes,
        animateEntrance,
        showAvatar,
        canRecall,
        isPinned,
        isEssence,
        canPin,
        canEssence,
        essenceEnabled,
        readReceiptLabel,
        readReceiptReaders.length,
        galleryItems,
        galleryIndex,
        isSelectionMode,
        displayStyle,
        onReply != null,
        onForward != null,
        onRecall != null,
        onDelete != null,
        onQuoteTap != null,
        onPinToggle != null,
        onEssenceToggle != null,
        onRetry != null,
        onEnterSelectionMode != null,
      ],
    );
  }
}

/// 新消息入场
class _MessageEntrance extends StatefulWidget {
  final bool animate;
  final Widget child;

  const _MessageEntrance({required this.animate, required this.child});

  @override
  State<_MessageEntrance> createState() => _MessageEntranceState();
}

class _MessageEntranceState extends State<_MessageEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  late final CurvedAnimation _progress = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutQuart,
  );
  late final CurvedAnimation _fade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.1, 1, curve: Curves.easeOut),
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.12),
    end: Offset.zero,
  ).animate(_progress);

  /// 播过动画后一直保持包装层
  bool _entered = false;

  @override
  void initState() {
    super.initState();
    _entered = widget.animate;
    if (_entered) _controller.forward();
  }

  @override
  void dispose() {
    if (_entered) {
      _progress.dispose();
      _fade.dispose();
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_entered) return widget.child;
    return FadeTransition(
      opacity: _fade,
      child: SizeTransition(
        sizeFactor: _progress,
        child: SlideTransition(position: _slide, child: widget.child),
      ),
    );
  }
}

class _MessageBubbleContent extends StatefulWidget {
  final ChatMessage message;
  final Uint8List? cachedBytes;
  final ValueChanged<ChatMessage>? onReply;
  final ValueChanged<ChatMessage>? onForward;
  final ValueChanged<ChatMessage>? onRecall;
  final ValueChanged<ChatMessage>? onDelete;
  final ValueChanged<int>? onQuoteTap;
  final bool showAvatar;
  final bool canRecall;
  final bool isPinned;
  final bool isEssence;
  final bool canPin;
  final bool canEssence;
  final bool essenceEnabled;
  final VoidCallback? onPinToggle;
  final VoidCallback? onEssenceToggle;
  final VoidCallback? onShowReaders;
  final ValueChanged<ChatMessage>? onEdit;
  final VoidCallback? onRetry;
  final String? readReceiptLabel;
  final String? readReceiptAvatarUrl;
  final List<TfReadReceiptReader> readReceiptReaders;
  final List<LightboxImageItem>? galleryItems;
  final int galleryIndex;
  final bool animateEntrance;
  final bool isSelectionMode;
  final VoidCallback? onEnterSelectionMode;

  /// 消息展示样式（bubble / compact / column）
  final String? displayStyle;

  const _MessageBubbleContent({
    required this.message,
    this.cachedBytes,
    this.animateEntrance = false,
    this.onReply,
    this.onForward,
    this.onRecall,
    this.onDelete,
    this.onQuoteTap,
    required this.showAvatar,
    required this.canRecall,
    this.isPinned = false,
    this.isEssence = false,
    this.canPin = false,
    this.canEssence = false,
    this.essenceEnabled = true,
    this.onPinToggle,
    this.onEssenceToggle,
    this.onShowReaders,
    this.onEdit,
    this.onRetry,
    this.readReceiptLabel,
    this.readReceiptAvatarUrl,
    this.readReceiptReaders = const [],
    this.galleryItems,
    this.galleryIndex = 0,
    this.isSelectionMode = false,
    this.onEnterSelectionMode,
    this.displayStyle,
  });

  @override
  State<_MessageBubbleContent> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<_MessageBubbleContent>
    with AutomaticKeepAliveClientMixin {
  static _MessageBubbleState? _activeHoverOwner;

  final GlobalKey _bubbleKey = GlobalKey();
  OverlayEntry? _hoverOverlay;
  Timer? _hoverShowTimer;
  Timer? _hoverHideTimer;
  Offset? _secondaryTapPosition;
  Offset? _longPressOrigin;
  Timer? _longPressTimer;
  bool _desktopMenuOpen = false;

  // 只有音视频需要保留状态
  @override
  bool get wantKeepAlive {
    final mime = widget.message.media?.mimeType ?? '';
    return mime.startsWith('audio/') || mime.startsWith('video/');
  }

  @override
  void dispose() {
    _longPressTimer?.cancel();
    _hoverShowTimer?.cancel();
    _hoverHideTimer?.cancel();
    _hideHoverActionsImmediately();
    super.dispose();
  }

  void _scheduleShowHoverActions() {
    if (widget.isSelectionMode) return;
    _hoverHideTimer?.cancel();
    _hoverShowTimer?.cancel();
    if (_activeHoverOwner != null && _activeHoverOwner != this) {
      _activeHoverOwner!._hideHoverActionsImmediately();
    }
    _hoverShowTimer = Timer(const Duration(milliseconds: 120), () {
      if (mounted) _showHoverActionsNow();
    });
  }

  void _showHoverActionsNow() {
    _hoverHideTimer?.cancel();
    if (_hoverOverlay != null) return;
    final bubbleBox =
        _bubbleKey.currentContext?.findRenderObject() as RenderBox?;
    final overlay = Overlay.of(context);
    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    if (bubbleBox == null || overlayBox == null) return;
    final actions = _hoverActions(context);
    final menuWidth = _hoverMenuWidth(actions);
    final bubbleTopLeft = bubbleBox.localToGlobal(
      Offset.zero,
      ancestor: overlayBox,
    );
    final left = (bubbleTopLeft.dx + bubbleBox.size.width - menuWidth - 4)
        .clamp(4.0, overlayBox.size.width - menuWidth - 4);
    final top = (bubbleTopLeft.dy - 32).clamp(4.0, overlayBox.size.height - 36);
    _hoverOverlay = OverlayEntry(
      builder: (context) => Positioned(
        left: left,
        top: top,
        width: menuWidth,
        height: 32,
        child: MouseRegion(
          onEnter: (_) {
            _hoverShowTimer?.cancel();
            _hoverHideTimer?.cancel();
          },
          onExit: (_) => _scheduleHideHoverActions(),
          child: KeyedSubtree(
            key: ValueKey('message-actions-${widget.message.id}'),
            child: _MessageHoverActionMenu(actions: actions),
          ),
        ),
      ),
    );
    _activeHoverOwner = this;
    Overlay.of(context).insert(_hoverOverlay!);
  }

  /// 桌面 hover 菜单的动作子集（来自 [buildMessageActions]）
  List<MessageAction> _hoverActions(BuildContext context) {
    return buildMessageActions(
      context,
      message: widget.message,
      canRecall: widget.canRecall,
      canPin: widget.canPin,
      canEssence: widget.canEssence,
      essenceEnabled: widget.essenceEnabled,
      isPinned: widget.isPinned,
      isEssence: widget.isEssence,
      onReply: widget.onReply,
      onForward: widget.onForward,
      onRecall: widget.onRecall,
      onDelete: widget.onDelete,
      onPinToggle: widget.onPinToggle,
      onShowReaders: widget.onShowReaders,
      onEdit: widget.onEdit,
      onEssenceToggle: widget.onEssenceToggle,
    ).where((action) => _hoverActionKinds.contains(action.kind)).toList();
  }

  void _scheduleHideHoverActions() {
    _hoverShowTimer?.cancel();
    _hoverHideTimer?.cancel();
    _hoverHideTimer = Timer(const Duration(milliseconds: 250), () {
      _hideHoverActionsImmediately();
    });
  }

  void _hideHoverActionsImmediately() {
    _hoverShowTimer?.cancel();
    _hoverHideTimer?.cancel();
    _hoverOverlay?.remove();
    _hoverOverlay = null;
    if (_activeHoverOwner == this) _activeHoverOwner = null;
  }

  void _handlePointerDown(PointerDownEvent event) {
    if ((event.buttons & kSecondaryButton) != 0) {
      _secondaryTapPosition = event.position;
      return;
    }
    if (event.buttons != kPrimaryButton) return;
    _longPressOrigin = event.position;
    _longPressTimer?.cancel();
    _longPressTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _longPressOrigin = null;
      _showActionSheet();
    });
  }

  void _handlePointerMove(PointerMoveEvent event) {
    final origin = _longPressOrigin;
    if (origin != null && (event.position - origin).distance > 12) {
      _cancelLongPress();
    }
  }

  void _cancelLongPress([PointerEvent? _]) {
    _longPressTimer?.cancel();
    _longPressTimer = null;
    _longPressOrigin = null;
  }

  bool _isRemotePath(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  void _showActionSheet() {
    Haptics.medium();
    final actions = buildMessageActions(
      context,
      message: widget.message,
      canRecall: widget.canRecall,
      canPin: widget.canPin,
      canEssence: widget.canEssence,
      essenceEnabled: widget.essenceEnabled,
      isPinned: widget.isPinned,
      isEssence: widget.isEssence,
      onReply: widget.onReply,
      onForward: widget.onForward,
      onRecall: widget.onRecall,
      onDelete: widget.onDelete,
      onPinToggle: widget.onPinToggle,
      onShowReaders: widget.onShowReaders,
      onEdit: widget.onEdit,
      onEssenceToggle: widget.onEssenceToggle,
      onEnterSelectionMode: widget.onEnterSelectionMode,
    );
    // 已撤回且本人无权处理
    if (actions.isEmpty) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _MessageActionSheet(actions: actions),
    );
  }

  List<MessageAction> _desktopMessageActions(BuildContext context) {
    return buildMessageActions(
      context,
      message: widget.message,
      canRecall: widget.canRecall,
      canPin: widget.canPin,
      canEssence: widget.canEssence,
      essenceEnabled: widget.essenceEnabled,
      isPinned: widget.isPinned,
      isEssence: widget.isEssence,
      onReply: widget.onReply,
      onForward: widget.onForward,
      onRecall: widget.onRecall,
      onDelete: widget.onDelete,
      onPinToggle: widget.onPinToggle,
      onShowReaders: widget.onShowReaders,
      onEdit: widget.onEdit,
      onEssenceToggle: widget.onEssenceToggle,
      onEnterSelectionMode: widget.onEnterSelectionMode,
    ).where((action) => _desktopMenuKinds.contains(action.kind)).toList();
  }

  bool _usesDesktopContextMenu(BuildContext context) {
    final platform = Theme.of(context).platform;
    return platform == TargetPlatform.windows ||
        platform == TargetPlatform.macOS ||
        platform == TargetPlatform.linux;
  }

  Future<void> _showDesktopMenu() {
    final position = _secondaryTapPosition;
    if (position == null) return Future.value();
    return _showDesktopMenuAt(position);
  }

  Future<void> _showDesktopMenuAt(Offset position) async {
    if (_desktopMenuOpen || !mounted) return;
    final colorScheme = Theme.of(context).colorScheme;
    final actions = _desktopMessageActions(context);
    if (actions.isEmpty) return;
    _desktopMenuOpen = true;
    try {
      await showAppContextMenu(
        context,
        globalPosition: position,
        items: [
          for (final action in actions)
            AppContextMenuItem(
              label: action.label,
              icon: action.icon,
              destructive: action.color == colorScheme.error,
              onSelected: action.onInvoke,
            ),
        ],
      );
    } finally {
      _desktopMenuOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    if (widget.message.isPlaceholder) {
      return _buildPlaceholderBubble(context);
    }

    final style =
        widget.displayStyle ??
        SettingsService.instance.getValue<String>(
          'messageDisplayStyle',
          'bubble',
        );
    final content = style == 'compact' || style == 'column'
        ? _buildLinearLayout(context, isCompact: style == 'compact')
        : _buildBubbleLayout(context);
    // 始终包一层（不会因为动画结束而重建子树的元素）
    return _MessageEntrance(animate: widget.animateEntrance, child: content);
  }

  Widget _buildPlaceholderBubble(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final progress = (widget.message.uploadProgress ?? 0.0).clamp(0.0, 1.0);

    final senderName = widget.message.senderName?.trim().isNotEmpty == true
        ? widget.message.senderName!
        : 'User ${widget.message.senderUid ?? ''}';
    final senderAvatar = widget.message.senderAvatar;

    final bubbleContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 14,
              child: Theme(
                data: Theme.of(context).copyWith(
                  progressIndicatorTheme: const ProgressIndicatorThemeData(
                    circularTrackPadding: EdgeInsets.zero,
                  ),
                ),
                child: CircularProgressIndicator(
                  value: progress > 0 ? progress : null,
                  strokeWidth: 2,
                  color: colorScheme.primary.withValues(alpha: 0.7),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              l10n.chatPlaceholderUploading((progress * 100).toInt()),
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
        if (progress > 0) ...[
          const SizedBox(height: 6),
          SizedBox(
            width: 180,
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 3,
              borderRadius: BorderRadius.circular(2),
              color: colorScheme.primary,
              backgroundColor: colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: TFSpace.md, vertical: 5),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 40, bottom: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    senderName,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatTime(widget.message.timestamp, context),
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.7,
                      ),
                    ),
                  ),
                  if (widget.message.editedAt != null) ...[
                    const SizedBox(width: 4),
                    _EditedMark(
                      color: colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.7,
                      ),
                      style: textTheme.labelSmall,
                    ),
                  ],
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAvatar(colorScheme, senderAvatar),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: bubbleContent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBubbleLayout(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final textColor = widget.message.isMe
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurfaceVariant;
    final containerColor = widget.message.isMe
        ? Color.alphaBlend(
            colorScheme.primaryContainer.withValues(alpha: 0.5),
            colorScheme.surface,
          )
        : colorScheme.surfaceContainer;
    final senderUid = widget.message.senderUid;
    final senderName = widget.message.senderName?.trim().isNotEmpty == true
        ? widget.message.senderName!
        : widget.message.isMe
        ? AuthState.instance.currentUser?.username ?? l10n.chatMeLabel
        : senderUid == null
        ? l10n.commonUnknown
        : l10n.chatUserFallback('$senderUid');
    final senderAvatar =
        widget.message.senderAvatar ??
        (widget.message.isMe ? AuthState.instance.currentUser?.avatar : null);

    // 滑动手势包装器
    final bubbleContent = Align(
      key: ValueKey('message-alignment-${widget.message.id}'),
      alignment: widget.message.isMe
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: TFSpace.md,
            vertical: 5,
          ),
          child: Stack(
            children: [
              MouseRegion(
                onEnter: (_) => _scheduleShowHoverActions(),
                onExit: (_) => _scheduleHideHoverActions(),
                child: Listener(
                  onPointerDown: _handlePointerDown,
                  onPointerMove: _handlePointerMove,
                  onPointerUp: _cancelLongPress,
                  onPointerCancel: _cancelLongPress,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onSecondaryTapDown: (details) =>
                        _secondaryTapPosition = details.globalPosition,
                    onSecondaryTap: _showDesktopMenu,
                    child: Column(
                      crossAxisAlignment: widget.message.isMe
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.isPinned)
                          Padding(
                            padding: EdgeInsets.only(
                              left: widget.message.isMe ? 0 : 40,
                              bottom: 2,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Symbols.push_pin,
                                  size: 12,
                                  color: textColor.withValues(alpha: 0.6),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  l10n.pinnedMessageLabel,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: textColor.withValues(alpha: 0.6),
                                      ),
                                ),
                              ],
                            ),
                          ),
                        if (widget.isEssence && widget.essenceEnabled)
                          Padding(
                            padding: EdgeInsets.only(
                              left: widget.message.isMe ? 0 : 40,
                              bottom: 2,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Symbols.auto_awesome,
                                  size: 12,
                                  color: textColor.withValues(alpha: 0.6),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  l10n.essenceName,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: textColor.withValues(alpha: 0.6),
                                      ),
                                ),
                              ],
                            ),
                          ),
                        if (!widget.message.isMe && widget.showAvatar)
                          Padding(
                            padding: const EdgeInsets.only(left: 40, bottom: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  senderName,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: textColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _formatTime(
                                    widget.message.timestamp,
                                    context,
                                  ),
                                  style: textTheme.labelSmall?.copyWith(
                                    color: textColor.withValues(alpha: 0.7),
                                  ),
                                ),
                                if (widget.message.editedAt != null) ...[
                                  const SizedBox(width: 4),
                                  _EditedMark(
                                    color: textColor.withValues(alpha: 0.7),
                                    style: textTheme.labelSmall,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        SizedBox(
                          width: double.infinity,
                          child: Row(
                            mainAxisAlignment: widget.message.isMe
                                ? MainAxisAlignment.end
                                : MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!widget.message.isMe) ...[
                                widget.showAvatar
                                    ? _buildAvatar(colorScheme, senderAvatar)
                                    : const SizedBox(width: 32),
                                const SizedBox(width: 8),
                              ],
                              Flexible(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Container(
                                        key: _bubbleKey,
                                        decoration: BoxDecoration(
                                          color: containerColor,
                                          // 半径语义 MessageBubbleShape
                                          borderRadius:
                                              MessageBubbleShape.standard(
                                                isOutgoing: widget.message.isMe,
                                              ).borderRadius,
                                          border: widget.message.mentionsMe
                                              ? Border.all(
                                                  color: colorScheme.tertiary,
                                                )
                                              : null,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        child: _buildMessageContent(
                                          context,
                                          colorScheme,
                                          textTheme,
                                          textColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    _buildStatusIndicator(context, textColor),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (widget.message.isMe)
                          Align(
                            key: ValueKey('message-time-${widget.message.id}'),
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 2, right: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _formatTime(
                                        widget.message.timestamp,
                                        context,
                                      ),
                                      style: textTheme.labelSmall?.copyWith(
                                        color: textColor.withValues(alpha: 0.7),
                                      ),
                                    ),
                                    if (widget.message.editedAt != null) ...[
                                      const SizedBox(width: 4),
                                      _EditedMark(
                                        color: textColor.withValues(alpha: 0.7),
                                        style: textTheme.labelSmall,
                                      ),
                                    ],
                                    if (widget.readReceiptLabel != null) ...[
                                    const SizedBox(width: 4),
                                    _MessageReadReceipt(
                                      label: widget.readReceiptLabel!,
                                      avatarUrl: widget.readReceiptAvatarUrl,
                                      readers: widget.readReceiptReaders,
                                      color: textColor.withValues(alpha: 0.7),
                                      style: textTheme.labelSmall,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // 移动端添加滑动手势支持
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      return MessageSwipeableWrapper(
        messageId: widget.message.id,
        isCurrentUser: widget.message.isMe,
        onReply: widget.onReply == null
            ? null
            : () => widget.onReply!(widget.message),
        onForward: widget.onForward == null
            ? null
            : () => widget.onForward!(widget.message),
        onShowMenu: _showActionSheet,
        child: bubbleContent,
      );
    }

    return bubbleContent;
  }

  // ---------- compact / column ----------

  bool get _linearMine => widget.message.isMe;

  String get _linearSenderName {
    final message = widget.message;
    if (message.senderName?.trim().isNotEmpty == true) {
      return message.senderName!;
    }
    if (message.isMe) {
      return AuthState.instance.currentUser?.username ?? 'Me';
    }
    return 'User ${message.senderUid ?? ''}';
  }

  String? get _linearSenderAvatar {
    final message = widget.message;
    return message.senderAvatar ??
        (message.isMe ? AuthState.instance.currentUser?.avatar : null);
  }

  /// 弄点区分色
  Color _linearSenderColor(ColorScheme colorScheme) {
    if (_linearMine) return colorScheme.primary;
    final uid = widget.message.senderUid ?? 0;
    final hue = (uid.abs() * 137.508) % 360.0;
    final dark = colorScheme.brightness == Brightness.dark;
    return HSLColor.fromAHSL(
      1,
      hue,
      dark ? 0.55 : 0.6,
      dark ? 0.78 : 0.34,
    ).toColor();
  }

  Widget _buildLinearLayout(BuildContext context, {required bool isCompact}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final mine = _linearMine;
    final showHeader = widget.showAvatar;
    final textColor = mine
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurface;
    final nameColor = _linearSenderColor(colorScheme);
    final timeColor = colorScheme.onSurfaceVariant.withValues(alpha: 0.75);

    final header = <Widget>[
      if (widget.isPinned)
        _linearBadge(
          text: l10n.pinnedMessageLabel,
          icon: Symbols.push_pin,
          color: timeColor,
        ),
      if (widget.isEssence && widget.essenceEnabled)
        _linearBadge(
          text: l10n.essenceName,
          icon: Symbols.auto_awesome,
          color: timeColor,
        ),
    ];

    final content = _buildMessageContent(
      context,
      colorScheme,
      textTheme,
      textColor,
    );

    return Align(
      key: ValueKey('message-alignment-${widget.message.id}'),
      alignment: Alignment.centerLeft,
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: isCompact ? 1 : 3,
          ),
          child: Stack(
            children: [
              MouseRegion(
                onEnter: (_) => _scheduleShowHoverActions(),
                onExit: (_) => _scheduleHideHoverActions(),
                child: Listener(
                  onPointerDown: _handlePointerDown,
                  onPointerMove: _handlePointerMove,
                  onPointerUp: _cancelLongPress,
                  onPointerCancel: _cancelLongPress,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onSecondaryTapDown: (details) =>
                        _secondaryTapPosition = details.globalPosition,
                    onSecondaryTap: _showDesktopMenu,
                    child: Row(
                      crossAxisAlignment: mine
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        if (!isCompact)
                          showHeader
                              ? Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: _buildAvatar(
                                    colorScheme,
                                    _linearSenderAvatar,
                                  ),
                                )
                              : const SizedBox(width: 40),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (header.isNotEmpty) ...[
                                for (final badge in header)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 2),
                                    child: badge,
                                  ),
                                const SizedBox(height: 2),
                              ],
                              if (showHeader)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.max,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          _linearSenderName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodySmall?.copyWith(
                                            color: nameColor,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _formatTime(
                                          widget.message.timestamp,
                                          context,
                                        ),
                                        style: textTheme.labelSmall?.copyWith(
                                          color: timeColor,
                                        ),
                                      ),
                                      if (widget.message.editedAt != null) ...[
                                        const SizedBox(width: 4),
                                        _EditedMark(
                                          color: timeColor.withValues(alpha: 0.7),
                                          style: textTheme.labelSmall,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              // 消息内容宽度封顶
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 720,
                                ),
                                child: KeyedSubtree(
                                  key: _bubbleKey,
                                  child: content,
                                ),
                              ),
                              if (mine && widget.readReceiptLabel != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: _MessageReadReceipt(
                                    label: widget.readReceiptLabel!,
                                    avatarUrl: widget.readReceiptAvatarUrl,
                                    color: timeColor.withValues(alpha: 0.7),
                                    style: textTheme.labelSmall,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (mine &&
                            widget.message.status != MessageStatus.sent) ...[
                          const SizedBox(width: 6),
                          _buildStatusIndicator(context, timeColor),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _linearBadge({
    required String text,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 11, color: color)),
      ],
    );
  }

  /// 气泡前的头像
  /// 点击跳转发消息者的用户主页。
  ///
  /// 🐶🐟⛵️你真不看一眼 AI 写了啥吗
  Widget _buildAvatar(ColorScheme colorScheme, String? senderAvatar) {
    final avatar = CircleAvatar(
      radius: 16,
      backgroundColor: colorScheme.primaryContainer,
      child: senderAvatar != null
          ? ClipOval(
              child: DataSavingImage(
                url: senderAvatar,
                width: 32,
                height: 32,
                fit: BoxFit.cover,
              ),
            )
          : Icon(Icons.person, size: 18, color: colorScheme.onPrimaryContainer),
    );
    final uid = widget.message.senderUid;
    if (uid == null || uid < 0) return avatar;
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: () => context.push('/user/$uid'),
      child: avatar,
    );
  }

  Widget _buildStatusIndicator(BuildContext context, Color textColor) {
    if (!widget.message.isMe || widget.message.status == MessageStatus.sent) {
      return const SizedBox.shrink();
    }
    if (widget.message.status == MessageStatus.pending) {
      return SizedBox.square(
        dimension: 10,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: textColor.withValues(alpha: 0.7),
        ),
      );
    }
    if (widget.message.status == MessageStatus.failed) {
      final l10n = AppLocalizations.of(context)!;
      return Tooltip(
        message: localizeFailureReason(l10n, widget.message.ackError),
        child: GestureDetector(
          onTap: widget.onRetry,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Icon(
              Icons.error_outline,
              size: 13,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  static final DateFormat _hmFormat = DateFormat.Hm();
  static final Map<String, DateFormat> _weekdayFormats = {};
  static final Map<String, DateFormat> _dateOnlyFormats = {};
  static final Map<String, String> _resolvedLocaleNames = {};
  static String _localeName(Locale locale) =>
      _resolvedLocaleNames.putIfAbsent(locale.toString(), () {
        if (locale.languageCode == 'och') return 'zh';
        final full = locale.toString();
        try {
          DateFormat.E(full).format(DateTime(2000));
          return full;
        } catch (_) {
          return locale.languageCode;
        }
      });

  String _formatTime(DateTime time, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(time.year, time.month, time.day);

    if (messageDate == today) {
      return _hmFormat.format(time);
    }
    final localeName = _localeName(Localizations.localeOf(context));
    if (messageDate == today.subtract(const Duration(days: 1))) {
      return '${l10n.chatYesterday} ${_hmFormat.format(time)}';
    }
    if (now.difference(time).inDays < 7) {
      final weekday = _weekdayFormats.putIfAbsent(
        localeName,
        () => DateFormat.E(localeName),
      );
      return '${weekday.format(time)} ${_hmFormat.format(time)}';
    }
    final dateOnly = _dateOnlyFormats.putIfAbsent(
      localeName,
      () => DateFormat.MMMd(localeName).add_Hm(),
    );
    return dateOnly.format(time);
  }

  Widget _buildMessageContent(
    BuildContext context,
    ColorScheme colorScheme,
    TextTheme textTheme,
    Color textColor,
  ) {
    if (widget.message.isDeleted) {
      return _buildTombstone(context, colorScheme, textTheme);
    }
    final forward = widget.message.forwardedMessage;
    final Widget content = forward != null && forward.contentType == 'redirect'
        ? _buildForwardCompositePlaceholder(context, textColor, textTheme)
        : switch (widget.message.type) {
            MessageType.image => _buildImageMessage(context, colorScheme),
            MessageType.video => _buildVideoMessage(context, colorScheme),
            MessageType.audio => _buildAudioMessage(context, colorScheme),
            MessageType.file => _buildFileMessage(
              context,
              colorScheme,
              textTheme,
            ),
            MessageType.mergedForward => _buildMergedForwardMessage(
              context,
              colorScheme,
              textTheme,
            ),
            MessageType.unsupported => _UnsupportedMessageView(
              message: widget.message,
            ),
            MessageType.forward ||
            MessageType.text => _buildTextMessage(
              context,
              colorScheme,
              textTheme,
            ),
          };
    final contentWithProgress = _wrapWithUploadProgress(content);
    if (forward != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildForwardMarker(context, forward, textColor),
          contentWithProgress,
        ],
      );
    }
    // 合并转发消息
    if (widget.message.type == MessageType.mergedForward) {
      return contentWithProgress;
    }
    final quote = widget.message.quotePreview ?? widget.message.forwardPreview;
    if (quote == null) return contentWithProgress;
    final isForward = widget.message.forwardPreview != null;
    return Column(
      crossAxisAlignment: widget.message.isMe
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: _buildQuotePreview(
            context,
            quote,
            isForward: isForward,
            textColor: textColor,
          ),
        ),
        contentWithProgress,
      ],
    );
  }

  Widget _wrapWithUploadProgress(Widget content) {
    final message = widget.message;
    if (!message.isMe || message.status != MessageStatus.pending) {
      return content;
    }
    if (message.media == null) return content;
    final clientMid = message.clientMid;
    if (clientMid == null) return content;

    return Stack(
      children: [
        content,
        Positioned.fill(
          child: IgnorePointer(
            child: _UploadProgressOverlay(clientMid: clientMid),
          ),
        ),
      ],
    );
  }

  Widget _buildTombstone(
    BuildContext context,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Symbols.block, size: 16, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(
          AppLocalizations.of(context)!.messageRecalled,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildQuotePreview(
    BuildContext context,
    QuotedMessagePreview quote, {
    required bool isForward,
    required Color textColor,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final quoteAttachment =
        quote.contentType == 'file' && quote.fileHash != null
        ? FileAttachment(
            hash: quote.fileHash!,
            fileName: quote.fileName ?? quote.fileHash!,
          )
        : null;
    final quoteIsAudio = quoteAttachment?.isAudio ?? false;
    // 引用媒体类型
    MessageType? quoteMediaType;
    if (quote.contentType == 'file') {
      if (quoteAttachment == null) {
        quoteMediaType =
            legacyPlaceholderType(quote.content) ?? MessageType.file;
      } else if (quoteAttachment.isImage) {
        quoteMediaType = MessageType.image;
      } else if (quoteAttachment.isVideo) {
        quoteMediaType = MessageType.video;
      } else if (quoteAttachment.isAudio) {
        quoteMediaType = MessageType.audio;
      } else {
        quoteMediaType = MessageType.file;
      }
    }
    final text = quote.isDeleted
        ? l10n.messageQuoteRecalled
        : quote.isMissing
        ? l10n.messageQuoteMissing
        : quote.contentType == 'redirect'
        ? l10n.messageQuoteMergedForward
        : quote.contentType == 'forward'
        ? l10n.forwardMessageLabel
        : quoteMediaType != null
        ? mediaPreviewText(
            quoteMediaType,
            quote.fileName,
            l10n,
            fileHash: quote.fileHash,
          )
        : quote.content;
    final senderLabel = quote.senderName?.trim().isNotEmpty == true
        ? quote.senderName!
        : quote.senderUid != null
        ? 'UID:${quote.senderUid}'
        : '';
    final canOpen = !quote.isDeleted && !quote.isMissing && quote.mid != null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Material(
        color: colorScheme.primaryFixedDim.withValues(alpha: 0.4),
        child: InkWell(
          onTap: canOpen ? () => widget.onQuoteTap?.call(quote.mid!) : null,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isForward ? Symbols.forward : Symbols.reply,
                      size: 14,
                      color: textColor,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        isForward
                            ? senderLabel.isEmpty
                                  ? l10n.messageActionForward
                                  : '${l10n.messageActionForward} $senderLabel'
                            : quote.isMissing
                            ? l10n.messageQuoteMissing
                            : l10n.messageReplyingTo(senderLabel),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  text.isEmpty ? l10n.messageQuoteMissing : text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: textColor),
                ),
                if (quoteAttachment != null && !quoteIsAudio)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 120,
                        maxWidth: 180,
                        maxHeight: 96,
                      ),
                      child: FileAttachmentView(
                        attachment: quoteAttachment,
                        compact: true,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextMessage(
    BuildContext context,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final textColor = widget.message.isMe
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurface;
    final textStyle = textTheme.bodyMedium?.copyWith(color: textColor);

    final hasStickers = _stickerTestPattern.hasMatch(widget.message.text);
    if (hasStickers) {
      return StickerTextRenderer(text: widget.message.text, style: textStyle);
    }

    final settingsService = SettingsService.instance;
    final enableMarkdown = settingsService.getValue<bool>(
      'enableMarkdownRendering',
      true,
    );

    return enableMarkdown
        ? Theme(
            data: Theme.of(
              context,
            ).copyWith(textTheme: textTheme.copyWith(bodyMedium: textStyle)),
            child: MarkdownRenderer(
              data: widget.message.text,
              selectable: true,
              selectionContextMenuBuilder: _buildMessageTextContextMenu,
            ),
          )
        : Text(widget.message.text, style: textStyle);
  }

  Widget _buildMessageTextContextMenu(
    BuildContext context,
    SelectableRegionState state,
  ) {
    if (_usesDesktopContextMenu(context)) {
      // 桌面右键文本统一弹出应用消息菜单
      // 不使用文本选区工具栏样式
      final position = state.contextMenuAnchors.primaryAnchor;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ContextMenuController.removeAny();
        unawaited(_showDesktopMenuAt(position));
      });
      return const SizedBox.shrink();
    }
    final actions = _desktopMessageActions(context);
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: state.contextMenuAnchors,
      buttonItems: [
        ...state.contextMenuButtonItems,
        for (final action in actions)
          ContextMenuButtonItem(
            label: action.label,
            onPressed: () {
              ContextMenuController.removeAny();
              action.onInvoke();
            },
          ),
      ],
    );
  }

  Widget _buildImageMessage(BuildContext context, ColorScheme colorScheme) {
    final media = widget.message.media;
    if (media == null) {
      return _buildTextMessage(
        context,
        colorScheme,
        Theme.of(context).textTheme,
      );
    }

    // 本地字节仍在，which means 自己刚发送的图片！
    if (media.fileHash != null && widget.cachedBytes == null) {
      return _buildRemoteAttachment(media);
    }
    return GestureDetector(
      onTap: () async {
        Map<String, dynamic>? exifData;
        try {
          Uint8List bytes;
          if (widget.cachedBytes != null) {
            bytes = widget.cachedBytes!;
          } else if (!kIsWeb &&
              media.path.isNotEmpty &&
              !_isRemotePath(media.path)) {
            final file = File(media.path);
            bytes = await file.readAsBytes();
          } else {
            bytes = Uint8List(0);
          }

          if (bytes.isNotEmpty) {
            final tags = await readExifFromBytes(bytes);

            if (tags.isNotEmpty) {
              exifData = {};
              if (tags.containsKey('Image DateTime')) {
                exifData['DateTime'] = tags['Image DateTime'].toString();
              }
              if (tags.containsKey('Image Model')) {
                exifData['Model'] = tags['Image Model'].toString();
              }
              if (tags.containsKey('EXIF ISOSpeedRatings')) {
                exifData['ISOSpeedRatings'] = tags['EXIF ISOSpeedRatings']
                    .toString();
              }
              if (tags.containsKey('EXIF FNumber')) {
                exifData['FNumber'] = tags['EXIF FNumber'].toString();
              }
              if (tags.containsKey('EXIF ExposureTime')) {
                exifData['ExposureTime'] = tags['EXIF ExposureTime'].toString();
              }
              if (tags.containsKey('EXIF FocalLength')) {
                exifData['FocalLength'] = tags['EXIF FocalLength'].toString();
              }
            }
          }
        } catch (e) {
          talker.error('Failed to read EXIF', e);
        }

        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ImageLightbox(
                imagePath: media.path,
                imageBytes: widget.cachedBytes,
                heroTag: 'image_${widget.message.id}',
                exifData: exifData,
                items: widget.galleryItems,
                initialIndex: widget.galleryIndex,
              ),
            ),
          );
        }
      },
      child: Hero(
        tag: 'image_${widget.message.id}',
        child: ClipRRect(
          borderRadius: const MessageBubbleShape.embedded().borderRadius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300, maxHeight: 400),
            child: OptimizedImage(
              provider: widget.cachedBytes != null
                  ? MemoryImage(widget.cachedBytes!)
                  : _isRemotePath(media.path)
                  ? NetworkImage(media.path)
                  : FileImage(File(media.path)),
              fit: BoxFit.cover,
              gaplessPlayback: true,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVideoMessage(BuildContext context, ColorScheme colorScheme) {
    final media = widget.message.media;
    if (media == null) {
      return _buildTextMessage(
        context,
        colorScheme,
        Theme.of(context).textTheme,
      );
    }

    if (media.fileHash != null && widget.cachedBytes == null) {
      return _buildRemoteAttachment(media);
    }
    return ClipRRect(
      borderRadius: const MessageBubbleShape.embedded().borderRadius,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300, maxHeight: 400),
        child: AspectRatio(
          aspectRatio: media.aspectRatio ?? 16 / 9,
          child: VideoViewer(
            videoPath: media.path,
            videoBytes: widget.cachedBytes,
            aspectRatio: media.aspectRatio ?? 16 / 9,
            autoplay: false,
          ),
        ),
      ),
    );
  }

  Widget _buildAudioMessage(BuildContext context, ColorScheme colorScheme) {
    final media = widget.message.media;
    if (media == null) {
      return _buildTextMessage(
        context,
        colorScheme,
        Theme.of(context).textTheme,
      );
    }

    // 语音消息（带时长元数据）
    // 用波形气泡渲染
    if (media.durationMs != null) {
      return VoiceMessageBubble(
        audioPath: media.path,
        audioBytes: widget.cachedBytes,
        durationMs: media.durationMs,
        fileHash: media.fileHash,
      );
    }

    if (media.fileHash != null && widget.cachedBytes == null) {
      return _buildRemoteAttachment(media);
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: AudioPlayer(
        audioPath: media.path,
        audioBytes: widget.cachedBytes,
        filename: media.fileName,
        autoplay: false,
        durationMs: media.durationMs,
      ),
    );
  }

  Widget _buildFileMessage(
    BuildContext context,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final media = widget.message.media;
    if (media == null) {
      return _buildTextMessage(context, colorScheme, textTheme);
    }

    return _buildRemoteAttachment(media);
  }

  /// 单条转发顶部的转发标记
  Widget _buildForwardMarker(
    BuildContext context,
    ForwardedMessagePreview forward,
    Color textColor,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final senderLabel = redirectSenderName(
      forward.senderUid,
      l10n,
      frozenName: forward.senderName,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: textColor.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Symbols.forward,
              size: 13,
              color: textColor.withValues(alpha: 0.9),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                l10n.forwardedFrom(senderLabel),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: textColor.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 被转发的复合消息
  Widget _buildForwardCompositePlaceholder(
    BuildContext context,
    Color textColor,
    TextTheme textTheme,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Symbols.history,
          size: 16,
          color: textColor.withValues(alpha: 0.75),
        ),
        const SizedBox(width: 6),
        Text(
          l10n.forwardCompositeMessage,
          style: textTheme.bodyMedium?.copyWith(
            color: textColor.withValues(alpha: 0.85),
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildMergedForwardMessage(
    BuildContext context,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final preview = widget.message.mergedForward;
    if (preview == null) {
      return _buildTextMessage(context, colorScheme, textTheme);
    }
    final textColor = widget.message.isMe
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurface;

    final isSingle = preview.version == 1 && preview.messages.length <= 1;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: isSingle
          ? RedirectInlineContent(redirect: preview, textColor: textColor)
          : RedirectMessageCard(redirect: preview, textColor: textColor),
    );
  }

  Widget _buildRemoteAttachment(MessageMedia media) {
    final hash = media.fileHash ?? media.path;
    final sourceUrl = _isRemotePath(media.path) ? media.path : null;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: FileAttachmentView(
        attachment: FileAttachment(
          hash: hash,
          fileName: media.fileName ?? hash,
          fileSize: media.fileSize,
          mimeType: media.mimeType,
          width: media.width,
          height: media.height,
          blurhash: media.blurhash,
          hasThumb: media.hasThumb,
        ),
        sourceUrl: sourceUrl,
        bytes: widget.cachedBytes,
        durationMs: media.durationMs,
        galleryItems: widget.galleryItems,
        galleryIndex: widget.galleryIndex,
      ),
    );
  }
}

class _UploadProgressOverlay extends ConsumerWidget {
  final String clientMid;

  const _UploadProgressOverlay({required this.clientMid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final task = ref.watch(
      taskManagerProvider.select((tasks) {
        for (final t in tasks) {
          if (t.clientMid == clientMid) return t;
        }
        return null;
      }),
    );

    if (task == null ||
        (task.status != FileTaskStatus.preparing &&
            task.status != FileTaskStatus.transferring)) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final progress = task.progress;
    final isInstantUpload =
        task.status == FileTaskStatus.preparing && progress == null;

    return Container(
      // 柔和半透明遮罩
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorScheme.surface.withValues(alpha: 0.0),
            colorScheme.surface.withValues(alpha: 0.92),
          ],
          stops: const [0.3, 1.0],
        ),
      ),
      alignment: Alignment.bottomCenter,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox.square(
                dimension: 14,
                child: Theme(
                  data: Theme.of(context).copyWith(
                    progressIndicatorTheme: const ProgressIndicatorThemeData(
                      circularTrackPadding: EdgeInsets.zero,
                    ),
                  ),
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 2,
                    color: isInstantUpload
                        ? colorScheme.tertiary
                        : colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  isInstantUpload
                      ? l10n.chatInstantUploadProgress
                      : l10n.chatUploadingProgress(task.progressLabel),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (progress != null && progress > 0) ...[
            const SizedBox(height: 6),
            SizedBox(
              width: 180,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 3,
                  color: colorScheme.primary,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MessageHoverActionMenu extends StatelessWidget {
  final List<MessageAction> actions;

  const _MessageHoverActionMenu({required this.actions});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final children = <Widget>[];
    for (var i = 0; i < actions.length; i++) {
      final action = actions[i];
      if (i > 0 && action.kind != MessageActionKind.forward) {
        children.add(
          Container(
            width: 1,
            height: 24,
            color: colorScheme.outlineVariant,
            margin: const EdgeInsets.symmetric(horizontal: 4),
          ),
        );
      }
      children.add(
        SizedBox.square(
          dimension: _hoverMenuButtonSize,
          child: IconButton(
            icon: Icon(action.icon, size: 16, color: action.color),
            onPressed: action.onInvoke,
            tooltip: action.label,
            padding: EdgeInsets.zero,
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: const MessageBubbleShape.hoverBar().borderRadius,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

class _MessageActionSheet extends StatelessWidget {
  final List<MessageAction> actions;

  const _MessageActionSheet({required this.actions});

  /// 这些动作在 sheet 中相邻成组
  static const Set<MessageActionKind> _composeGroup = {
    MessageActionKind.reply,
    MessageActionKind.forward,
    MessageActionKind.selectMultiple,
  };

  static bool _sameGroup(MessageActionKind a, MessageActionKind b) =>
      _composeGroup.contains(a) && _composeGroup.contains(b);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SheetScaffold(
      titleText: l10n.messageActions,
      heightFactor: 0.7,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0 && !_sameGroup(actions[i - 1].kind, actions[i].kind))
              const Divider(height: 17),
            _ActionListTile(
              icon: actions[i].icon,
              label: actions[i].label,
              color: actions[i].color,
              onTap: () {
                Navigator.pop(context);
                actions[i].onInvoke();
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionListTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _ActionListTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 48,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: Icon(icon, color: color),
      title: Text(label, style: color == null ? null : TextStyle(color: color)),
      onTap: onTap,
    );
  }
}

/// 已读回执
/// 首次出现时轻微淡入上浮
class _MessageReadReceipt extends StatelessWidget {
  final String label;
  final String? avatarUrl;
  final List<TfReadReceiptReader> readers;
  final Color color;
  final TextStyle? style;

  /// 最多画两个头像（再多就把宽度撑开了）
  static const int _maxAvatars = 2;
  static const double _radius = 7;
  static const double _overlap = 4;

  const _MessageReadReceipt({
    required this.label,
    required this.color,
    this.avatarUrl,
    this.readers = const [],
    this.style,
  });

  Widget _avatar(BuildContext context, TfReadReceiptReader reader) {
    final profile = ChatDataService.instance.getUser('U${reader.uid}');
    final url = profile?.avatar;
    final name = profile?.username ?? reader.name;
    return CircleAvatar(
      radius: _radius,
      backgroundColor: color.withValues(alpha: 0.15),
      backgroundImage: url == null
          ? null
          : resizedImageProvider(
              NetworkImage(url),
              MediaQuery.devicePixelRatioOf(context),
              width: _radius.toInt() * 2,
              height: _radius.toInt() * 2,
            ),
      child: url != null
          ? null
          : Text(
              name.isEmpty ? '?' : name.characters.first.toUpperCase(),
              style: TextStyle(
                fontSize: 8,
                height: 1,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final avatar = avatarUrl;
    final visibleReaders = readers.take(_maxAvatars).toList(growable: false);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (visibleReaders.isNotEmpty) ...[
          SizedBox(
            width: _radius * 2 + (_radius * 2 - _overlap) * (visibleReaders.length - 1),
            height: _radius * 2,
            child: Stack(
              children: [
                for (var i = 0; i < visibleReaders.length; i++)
                  Positioned(
                    left: i * (_radius * 2 - _overlap),
                    child: _avatar(context, visibleReaders[i]),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 3),
        ] else if (avatar != null)
          CircleAvatar(
            radius: _radius,
            backgroundColor: color.withValues(alpha: 0.15),
            backgroundImage: resizedImageProvider(
              NetworkImage(avatar),
              MediaQuery.devicePixelRatioOf(context),
              width: 14,
              height: 14,
            ),
          )
        else
          Icon(Icons.done_all, size: 12, color: color),
        if (visibleReaders.isEmpty && avatar != null) const SizedBox(width: 3),
        Text(label, style: style?.copyWith(color: color)),
      ],
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: TFMotion.respecting(context, TFMotion.fast),
      curve: TFMotion.standard,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 2),
          child: child,
        ),
      ),
      child: content,
    );
  }
}

/// 已编辑
class _EditedMark extends StatelessWidget {
  const _EditedMark({required this.color, this.style});

  final Color color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Text(
      l10n?.chatMessageEdited ?? '',
      style: style?.copyWith(color: color),
    );
  }
}

/// 当前版本无法识别的消息类型
class _UnsupportedMessageView extends HookWidget {
  const _UnsupportedMessageView({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final expanded = useState(false);
    final rawPayload = message.rawPayload;
    String? rawText;
    if (rawPayload != null) {
      try {
        rawText = const JsonEncoder.withIndent('  ').convert(rawPayload);
      } catch (_) {
        rawText = rawPayload.toString();
      }
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.info_outline,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  l10n.messageUnsupported,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (rawText != null && rawText.isNotEmpty) ...[
            const SizedBox(height: 2),
            TextButton.icon(
              onPressed: () => expanded.value = !expanded.value,
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
              icon: Icon(
                expanded.value ? Icons.expand_less : Icons.code,
                size: 16,
              ),
              label: Text(
                expanded.value
                    ? l10n.messageUnsupportedHideRaw
                    : l10n.messageUnsupportedViewRaw,
                style: textTheme.labelMedium,
              ),
            ),
            if (expanded.value)
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxHeight: 240),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.65,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SelectableText(
                      rawText,
                      contextMenuBuilder: buildAppSelectableTextContextMenu,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        height: 1.4,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
