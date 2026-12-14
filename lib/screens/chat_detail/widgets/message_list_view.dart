import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:super_sliver_list/super_sliver_list.dart';
import '../../../models/message_model.dart';
import '../../../models/room_message_history.dart';
import '../../../models/chat_model.dart';
import '../../../models/settings_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/message_bubble.dart';
import '../../../widgets/media/image_lightbox.dart';
import '../../../widgets/ui/empty_state.dart';
import '../../../widgets/ui/error_state.dart';
import '../../../widgets/ui/refreshable.dart';
import '../../../widgets/ui/skeleton.dart';
import '../../../theme/tokens.dart';
import '../../../providers/chat/image_gallery_provider.dart';
import '../../../services/api/tf_api_client.dart' show TfReadReceiptReader;
import '../../../services/chat_data_service.dart' show ChatDataService;
import '../../../widgets/ui/flash_highlight.dart';

class _MessageRowKey extends ValueKey<String> {
  final int chronologicalIndex;
  final int reverseIndex;

  const _MessageRowKey(super.value, this.chronologicalIndex, this.reverseIndex);
}

const int entranceAnimationBatchLimit = 10;

void _noopMessage(ChatMessage message) {}

String chatMessageStableKey(ChatMessage message) =>
    message.clientMid?.isNotEmpty == true
    ? message.localIdentityKey
    : message.mid?.toString() ?? message.localIdentityKey;

/// 尾部新追加消息的稳定键
Set<String> newlyAppendedMessageKeys(
  List<ChatMessage> previous,
  List<ChatMessage> next, {
  int batchLimit = entranceAnimationBatchLimit,
}) {
  final added = next.length - previous.length;
  if (added <= 0 || added > batchLimit || previous.isEmpty) return const {};
  final sharedPrefix =
      previous is RoomMessageSnapshot &&
      next is RoomMessageSnapshot &&
      next.extendsSnapshot(previous);
  if (!sharedPrefix) {
    for (var i = 0; i < previous.length; i++) {
      if (identical(previous[i], next[i])) continue;
      if (chatMessageStableKey(previous[i]) != chatMessageStableKey(next[i])) {
        return const {};
      }
    }
  }
  return {
    for (var i = previous.length; i < next.length; i++)
      chatMessageStableKey(next[i]),
  };
}

/// 消息列表视图
class MessageListView extends StatelessWidget {
  final List<ChatMessage> messages;
  final ScrollController scrollController;

  /// 按索引跳转的控制器（SuperSliverList 专用）。
  ///
  /// 由父级 State 持有：跳转通常发生在消息列表之外（引用条、搜索结果、
  /// 置顶消息），控制器需要跨越它们的生命周期。
  final ListController? listController;
  final List<LightboxImageItem> galleryItems;
  final Map<String, int> imageIndexById;
  final List<int> essenceMids;
  final List<PinnedMessage> pinnedMessages;
  final bool essenceEnabled;
  final ChatRoom? currentRoom;
  final bool canModerateGroup;
  final VoidCallback onRefresh;
  final Function(ChatMessage) onReply;
  final Function(ChatMessage) onForward;
  final Function(ChatMessage) onRecall;
  final Function(ChatMessage)? onDelete;
  final Function(ChatMessage) onRetry;
  final ValueChanged<int> onQuoteTap;
  final Function(ChatMessage) onPinToggle;
  final Function(ChatMessage) onEssenceToggle;
  final bool Function(ChatMessage) canRecall;
  final bool Function(ChatMessage) canDeleteLocally;
  final String noMessagesText;
  final ColorScheme colorScheme;

  /// 需要闪烁提示
  final int? highlightedMid;

  final bool isLoading;

  /// 首屏加载失败
  final String? errorText;

  final bool isSelectionMode;
  final Set<String> selectedMessageKeys;
  final ValueChanged<ChatMessage> onEnterSelectionMode;
  final ValueChanged<ChatMessage> onToggleSelection;

  /// 已读回执
  final bool readReceiptEnabled;

  /// 私聊:对方已读序号
  /// 群聊：mid 已读人数。
  final int? peerReadSeq;
  final Map<int, int> groupReadCounts;

  /// 本轮新增消息
  final Set<String> entranceKeys;

  /// 点击中间还有 N 条消息
  final Function(ChatMessage message)? onLoadGap;

  /// 本轮进入会话时的第一条未读
  final String? unreadStartKey;

  /// 群聊某条消息已读名单
  final Function(ChatMessage message)? onShowReaders;

  /// 编辑自己发出的文本消息
  final Function(ChatMessage message)? onEdit;

  /// 划掉以下是新消息分隔线
  final VoidCallback? onDismissUnread;

  const MessageListView({
    super.key,
    required this.messages,
    required this.scrollController,
    this.listController,
    required this.galleryItems,
    required this.imageIndexById,
    required this.essenceMids,
    required this.pinnedMessages,
    required this.essenceEnabled,
    required this.currentRoom,
    required this.canModerateGroup,
    required this.onRefresh,
    required this.onReply,
    required this.onForward,
    required this.onRecall,
    this.onDelete,
    this.onRetry = _noopMessage,
    required this.onQuoteTap,
    required this.onPinToggle,
    required this.onEssenceToggle,
    required this.canRecall,
    required this.canDeleteLocally,
    required this.noMessagesText,
    required this.colorScheme,
    this.isLoading = false,
    this.errorText,
    this.isSelectionMode = false,
    this.selectedMessageKeys = const {},
    this.onEnterSelectionMode = _noopMessage,
    this.onToggleSelection = _noopMessage,
    this.readReceiptEnabled = false,
    this.peerReadSeq,
    this.groupReadCounts = const {},
    this.entranceKeys = const {},
    this.onLoadGap,
    this.unreadStartKey,
    this.onShowReaders,
    this.onEdit,
    this.onDismissUnread,
    this.highlightedMid,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: SettingsService.instance.revisionOf(
        'messageDisplayStyle',
      ),
      builder: (context, _, _) => _buildList(context),
    );
  }

  Widget _buildList(BuildContext context) {
    final displayStyle = SettingsService.instance.getValue<String>(
      'messageDisplayStyle',
      'bubble',
    );
    final pinnedMidSet = <int>{for (final p in pinnedMessages) p.messageId};
    final essenceMidSet = essenceMids.toSet();

    if (messages.isEmpty) {
      if (isLoading) {
        return const MessageListSkeleton();
      }
      if (errorText != null) {
        return PullToRefresh.content(
          onRefresh: () async => onRefresh(),
          child: ErrorState(
            title: errorText!,
            retryLabel: AppLocalizations.of(context)!.retry,
            onRetry: onRefresh,
          ),
        );
      }
      return PullToRefresh.content(
        onRefresh: () async => onRefresh(),
        child: EmptyState(
          icon: Icons.chat_bubble_outline,
          title: noMessagesText,
        ),
      );
    }

    // 移动端自带滑动回复手势处理
    final themePlatform = Theme.of(context).platform;
    final bubbleHandlesSwipe =
        !kIsWeb &&
        (themePlatform == TargetPlatform.android ||
            themePlatform == TargetPlatform.iOS);

    // 列表 reverse + 新消息在 index 0
    // 所有既有气泡的 index 都会平移
    // 神秘 bug 调试半天
    Map<String, int>? indexByStableKey;
    int? findChildIndex(Key key) {
      if (key is! _MessageRowKey) return null;
      bool matches(int index) =>
          index >= 0 &&
          index < messages.length &&
          chatMessageStableKey(messages[index]) == key.value;

      final index = key.chronologicalIndex;
      if (matches(index)) return messages.length - 1 - index;
      final shifted = messages.length - 1 - key.reverseIndex;
      if (shifted != index && matches(shifted)) return key.reverseIndex;

      indexByStableKey ??= {
        for (var i = 0; i < messages.length; i++)
          chatMessageStableKey(messages[i]): i,
      };
      final messageIndex = indexByStableKey![key.value];
      if (messageIndex == null) return null;
      return messages.length - 1 - messageIndex;
    }

    // 已读回执只显示一处
    var readMarkerIndex = -1;
    final hasReadReceipts = currentRoom?.type == ChatType.group
        ? groupReadCounts.isNotEmpty
        : peerReadSeq != null;
    final history = messages;
    if (readReceiptEnabled &&
        hasReadReceipts &&
        history is RoomMessageSnapshot &&
        !history.hasDuplicateMids) {
      readMarkerIndex = currentRoom?.type == ChatType.group
          ? history.groupReadMarker(groupReadCounts)
          : history.peerReadMarker(peerReadSeq!);
    } else if (readReceiptEnabled && hasReadReceipts) {
      for (var i = messages.length - 1; i >= 0; i--) {
        final m = messages[i];
        if (m.isMe && !m.isDeleted && m.mid != null && _isReadByPeer(m)) {
          readMarkerIndex = i;
          break;
        }
      }
    }

    // 用 SuperSliverList 替换 ListView.builder
    return CustomScrollView(
      controller: scrollController,
      reverse: true,
      cacheExtent: 400,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          sliver: SuperSliverList.builder(
            listController: listController,
            itemCount: messages.length,
            findChildIndexCallback: findChildIndex,
            itemBuilder: (context, index) {
              final messageIndex = messages.length - 1 - index;
              final message = messages[messageIndex];
              final previous = messageIndex > 0
                  ? messages[messageIndex - 1]
                  : null;
              final showAvatar =
                  previous == null ||
                  previous.senderUid != message.senderUid ||
                  message.timestamp.difference(previous.timestamp).inMinutes >=
                      5;
              // 优先用 clientMid
              // TCP.ACK WAITING TRANSMISSTION((()))
              // ack id from clientMid -> mid
              // 不然会 sb reload
              final stableKey = chatMessageStableKey(message);
              final rowKey = _MessageRowKey(stableKey, messageIndex, index);

              // 事件行
              if (message.contentType == 'event') {
                return KeyedSubtree(
                  key: rowKey,
                  child: const SizedBox.shrink(),
                );
              }

              // 占位消息（对方上传中）
              if (message.isPlaceholder) {
                return KeyedSubtree(
                  key: rowKey,
                  child: MessageBubble(
                    key: ValueKey('bubble-$stableKey'),
                    message: message,
                    animateEntrance: false,
                    onReply: onReply,
                    onForward: onForward,
                    onRecall: onRecall,
                    onQuoteTap: onQuoteTap,
                    showAvatar: true,
                    canRecall: false,
                    canPin: false,
                    canEssence: false,
                    essenceEnabled: essenceEnabled,
                    displayStyle: displayStyle,
                  ),
                );
              }

              final canModerateMessage =
                  currentRoom?.type == ChatType.group &&
                  canModerateGroup &&
                  message.mid != null;
              final isEssenceMessage =
                  message.mid != null &&
                  essenceEnabled &&
                  essenceMidSet.contains(message.mid);

              final bubble = MessageBubble(
                key: ValueKey('bubble-$stableKey'),
                message: message,
                animateEntrance: entranceKeys.contains(stableKey),
                onReply: onReply,
                onForward: onForward,
                onRecall: onRecall,
                onDelete: canDeleteLocally(message)
                    ? (_) => onDelete?.call(message)
                    : null,
                onRetry: () => onRetry(message),
                onEdit: onEdit == null ? null : (m) => onEdit!(m),
                // 只有群聊、自己发的、已入库的消息才有谁读了
                onShowReaders:
                    onShowReaders != null &&
                        currentRoom?.type == ChatType.group &&
                        message.isMe
                    ? () => onShowReaders!(message)
                    : null,
                onQuoteTap: onQuoteTap,
                showAvatar: showAvatar,
                galleryItems: message.media == null || galleryItems.isEmpty
                    ? null
                    : galleryItems,
                galleryIndex: message.media == null
                    ? 0
                    : imageIndexById[imageGalleryKey(message)] ?? 0,
                canRecall: canRecall(message),
                isEssence: isEssenceMessage,
                isPinned:
                    message.mid != null && pinnedMidSet.contains(message.mid),
                canPin: canModerateMessage && !message.isDeleted,
                // 已撤回/已删除的消息不能再设为精华，但已设为精华的必须还能取消。
                canEssence:
                    canModerateMessage &&
                    essenceEnabled &&
                    (isEssenceMessage || !message.isDeleted),
                essenceEnabled: essenceEnabled,
                onPinToggle: message.mid != null
                    ? () => onPinToggle(message)
                    : null,
                onEssenceToggle: message.mid != null && essenceEnabled
                    ? () => onEssenceToggle(message)
                    : null,
                isSelectionMode: isSelectionMode,
                onEnterSelectionMode: isSelectionMode
                    ? null
                    : () => onEnterSelectionMode(message),
                readReceiptLabel: _readReceiptLabelFor(
                  context,
                  messageIndex,
                  message,
                  readMarkerIndex,
                ),
                readReceiptAvatarUrl: _readReceiptAvatarUrlFor(message),
                readReceiptReaders: _readReceiptReadersFor(
                  messageIndex,
                  message,
                  readMarkerIndex,
                ),
                displayStyle: displayStyle,
              );

              // 落点闪烁
              final highlighted =
                  message.mid != null && message.mid == highlightedMid
                  ? FlashHighlight(active: true, child: bubble)
                  : bubble;

              // 跳转窗口与相邻消息之间可能缺
              final currentSeq = message.roomSeq;
              final previousSeq = previous?.roomSeq;
              final gapCount =
                  (currentSeq != null &&
                      previousSeq != null &&
                      currentSeq - previousSeq > 1)
                  ? currentSeq - previousSeq - 1
                  : 0;

              final selectionWrapped = _SelectionWrapper(
                isSelectionMode: isSelectionMode,
                isSelected:
                    isSelectionMode && selectedMessageKeys.contains(stableKey),
                onTap: () => onToggleSelection(message),
                child: highlighted,
              );

              // 外层键始终存在
              final keyed = KeyedSubtree(key: rowKey, child: selectionWrapped);

              Widget wrapGap(Widget child) {
                final load = onLoadGap;
                final isUnreadStart =
                    unreadStartKey != null && stableKey == unreadStartKey;
                if (gapCount <= 0 && !isUnreadStart) return child;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (gapCount > 0 && load != null)
                      _MessageGapRow(
                        count: gapCount,
                        onTap: () => load(message),
                      ),
                    if (isUnreadStart) _UnreadDividerRow(
                      onDismiss: onDismissUnread,
                    ),
                    child,
                  ],
                );
              }

              if (bubbleHandlesSwipe) return wrapGap(keyed);

              return wrapGap(Dismissible(
                key: rowKey,
                direction: message.isDeleted || isSelectionMode
                    ? DismissDirection.none
                    : DismissDirection.endToStart,
                dismissThresholds: const {DismissDirection.endToStart: 0.22},
                resizeDuration: null,
                movementDuration: TFMotion.fast,
                confirmDismiss: (_) async {
                  onReply(message);
                  return false;
                },
                background: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: TFSpace.xxl),
                    child: Icon(Icons.reply, color: colorScheme.primary),
                  ),
                ),
                child: keyed,
              ));
            },
          ),
        ),
      ],
    );
  }

  /// 对方是否已读到我这条消息
  bool _isReadByPeer(ChatMessage message) {
    if (currentRoom?.type == ChatType.group) {
      return (groupReadCounts[message.mid!] ?? 0) > 0;
    }
    final seq = message.roomSeq;
    return seq != null && peerReadSeq != null && peerReadSeq! >= seq;
  }

  String? _readReceiptLabelFor(
    BuildContext context,
    int index,
    ChatMessage message,
    int readMarkerIndex,
  ) {
    if (!readReceiptEnabled || index != readMarkerIndex) return null;
    if (!message.isMe || message.isDeleted || message.mid == null) return null;
    final l10n = AppLocalizations.of(context)!;
    if (currentRoom?.type == ChatType.group) {
      final count = groupReadCounts[message.mid!];
      if (count == null || count <= 0) return null;
      return l10n.chatReadReceiptCount(count);
    }
    return l10n.chatReadReceiptRead;
  }

  /// 群聊已读回执的读者
  List<TfReadReceiptReader> _readReceiptReadersFor(
    int index,
    ChatMessage message,
    int readMarkerIndex,
  ) {
    if (currentRoom?.type != ChatType.group) return const [];
    if (!readReceiptEnabled || index != readMarkerIndex) return const [];
    final mid = message.mid;
    if (mid == null || !message.isMe || message.isDeleted) return const [];
    return ChatDataService.instance.groupReadersFor(mid);
  }

  /// 私聊已读回执附上对方头像
  String? _readReceiptAvatarUrlFor(ChatMessage message) {
    if (currentRoom?.type != ChatType.direct) return null;
    if (!message.isMe || message.isDeleted || message.mid == null) return null;
    final avatar = currentRoom?.avatar;
    return avatar == null || avatar.isEmpty ? null : avatar;
  }
}

class _SelectionWrapper extends StatelessWidget {
  static const double _paddingLeft = 10;
  static const double _indicatorSize = 22;
  static const double _paddingRight = 2;

  final bool isSelectionMode;
  final bool isSelected;
  final VoidCallback onTap;
  final Widget child;

  const _SelectionWrapper({
    required this.isSelectionMode,
    required this.isSelected,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final animDuration = TFMotion.respecting(context, TFMotion.base);

    return AnimatedContainer(
      duration: animDuration,
      curve: TFMotion.standard,
      decoration: BoxDecoration(
        color: isSelected
            ? colorScheme.primary.withValues(alpha: 0.10)
            : colorScheme.surface.withValues(alpha: 0),
        border: Border(
          left: BorderSide(
            color: isSelected ? colorScheme.primary : Colors.transparent,
            width: 3,
          ),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: isSelectionMode ? onTap : null,
          splashColor: colorScheme.primary.withValues(alpha: 0.08),
          highlightColor: colorScheme.primary.withValues(alpha: 0.04),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AnimatedSize(
                duration: animDuration,
                curve: TFMotion.standard,
                alignment: Alignment.centerLeft,
                child: isSelectionMode
                    ? Padding(
                        padding: const EdgeInsets.only(
                          left: _paddingLeft,
                          right: _paddingRight,
                        ),
                        child: _SelectionIndicator(isSelected: isSelected),
                      )
                    : const SizedBox(width: 0, height: 28),
              ),
              Expanded(
                child: IgnorePointer(ignoring: isSelectionMode, child: child),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionIndicator extends StatelessWidget {
  final bool isSelected;

  const _SelectionIndicator({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: TFMotion.respecting(context, TFMotion.base),
      curve: TFMotion.standard,
      width: _SelectionWrapper._indicatorSize,
      height: _SelectionWrapper._indicatorSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? colorScheme.primary : Colors.transparent,
        border: Border.all(
          color: isSelected
              ? colorScheme.primary
              : colorScheme.outline.withValues(alpha: 0.7),
          width: 2,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: colorScheme.primary.withValues(alpha: 0.28),
                  blurRadius: 6,
                  offset: const Offset(0, 1),
                ),
              ]
            : null,
      ),
      child: AnimatedScale(
        scale: isSelected ? 1 : 0.6,
        duration: TFMotion.respecting(context, TFMotion.fast),
        curve: TFMotion.pop,
        child: AnimatedOpacity(
          opacity: isSelected ? 1 : 0,
          duration: TFMotion.respecting(context, TFMotion.fast),
          child: Icon(
            Icons.check_rounded,
            size: 14,
            color: colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }
}

/// 中间缺提示行
class _MessageGapRow extends StatelessWidget {
  const _MessageGapRow({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: TFSpace.sm),
      child: Center(
        child: Material(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(TFRadius.pill),
          child: InkWell(
            borderRadius: BorderRadius.circular(TFRadius.pill),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: TFSpace.md,
                vertical: 6,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.unfold_more_rounded,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n?.chatLoadGapMessages(count) ?? '$count',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 未读分隔线 可横向划走
class _UnreadDividerRow extends StatelessWidget {
  const _UnreadDividerRow({this.onDismiss});

  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    const divider = _UnreadDivider();
    final dismiss = onDismiss;
    if (dismiss == null) return divider;
    return Dismissible(
      key: const ValueKey('chat-unread-divider'),
      direction: DismissDirection.horizontal,
      onDismissed: (_) => dismiss(),
      child: divider,
    );
  }
}

class _UnreadDivider extends StatelessWidget {
  const _UnreadDivider();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: TFSpace.sm),
      child: Row(
        children: [
          const SizedBox(width: TFSpace.md),
          Expanded(child: Divider(color: scheme.primary.withValues(alpha: 0.35))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: TFSpace.sm),
            child: Text(
              l10n?.chatUnreadDivider ?? '',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: Divider(color: scheme.primary.withValues(alpha: 0.35))),
          const SizedBox(width: TFSpace.md),
        ],
      ),
    );
  }
}
