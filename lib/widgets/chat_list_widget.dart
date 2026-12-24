import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import '../models/settings_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../models/chat_model.dart';
import '../l10n/app_localizations.dart';
import '../providers/chat/message_provider.dart';
import '../routes/chat_shell_navigator.dart';
import '../services/chat_data_service.dart';
import '../services/snackbar_service.dart';
import '../theme/tokens.dart';
import '../utils/haptics.dart';
import '../utils/talker.dart';
import '../utils/message_text.dart';
import 'app_context_menu.dart';
import 'optimized_image.dart';
import 'account/online_avatar_badge.dart';
import 'ui/empty_state.dart';
import 'ui/skeleton.dart';
import 'ui/refreshable.dart';

/// 测试或独立嵌入时可能没有祖先 ProviderScope
Widget ensureProviderScope(BuildContext context, Widget child) {
  try {
    ProviderScope.containerOf(context, listen: false);
    return child;
  } on StateError {
    return ProviderScope(child: child);
  }
}

const String _kPinnedExpandedKey = 'chatPinnedSectionExpanded';

class ChatListWidget extends StatelessWidget {
  /// 不传则自行订阅
  final List<ChatRoom>? chatRooms;

  /// 展示骨架屏，
  final bool isLoading;

  const ChatListWidget({super.key, this.chatRooms, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    final rooms = chatRooms;
    if (rooms != null) {
      return ensureProviderScope(
        context,
        _ChatListContent(chatRooms: rooms, isLoading: isLoading),
      );
    }
    return ListenableBuilder(
      listenable: ChatDataService.instance,
      builder: (context, _) => ensureProviderScope(
        context,
        _ChatListContent(
          chatRooms: ChatDataService.instance.rooms,
          isLoading: ChatDataService.instance.isLoading,
        ),
      ),
    );
  }
}

class _ChatListContent extends ConsumerWidget {
  final List<ChatRoom> chatRooms;
  final bool isLoading;

  const _ChatListContent({required this.chatRooms, this.isLoading = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (chatRooms.isEmpty) {
      if (isLoading) return const ListSkeleton();
      return ScrollableFill(
        child: EmptyState(
          icon: Icons.chat_bubble_outline,
          title: AppLocalizations.of(context)!.chatListEmpty,
        ),
      );
    }
    final pinnedRooms = chatRooms.where((room) => room.isPinned).toList();
    final unpinnedRooms = chatRooms.where((room) => !room.isPinned).toList();
    final selectedRoomId = _selectedRoomIdFromRoute(context);

    //  CustomScrollView + SliverList.builder 主列表按需构建
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (pinnedRooms.isNotEmpty)
          SliverToBoxAdapter(
            child: _buildPinnedSection(context, pinnedRooms, selectedRoomId),
          ),
        SliverList.builder(
          itemCount: unpinnedRooms.length,
          itemBuilder: (context, index) => _ChatRoomTile(
            room: unpinnedRooms[index],
            isSelected: unpinnedRooms[index].id == selectedRoomId,
          ),
        ),
      ],
    );
  }

  /// 从当前路由推断右栏正在打开的会话
  String? _selectedRoomIdFromRoute(BuildContext context) {
    try {
      final segments = GoRouterState.of(context).uri.pathSegments;
      if (segments.length >= 2 && segments.first == 'chat') {
        return segments[1];
      }
    } catch (_) {
      // no go router then byebye
    }
    return null;
  }

  Widget _buildPinnedSection(
    BuildContext context,
    List<ChatRoom> rooms,
    String? selectedRoomId,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        backgroundColor: colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.5,
        ),
        collapsedBackgroundColor: colorScheme.surfaceContainer.withValues(
          alpha: 0.5,
        ),
        title: Text(l10n.chatPinned),
        leading: const Icon(Icons.push_pin),
        // 折叠状态持久化
        initiallyExpanded: SettingsService.instance.getValue<bool>(
          _kPinnedExpandedKey,
          true,
        ),
        onExpansionChanged: (expanded) {
          unawaited(
            SettingsService.instance.setValue(_kPinnedExpandedKey, expanded),
          );
        },
        shape: const RoundedRectangleBorder(borderRadius: TFRadius.mdRadius),
        collapsedShape: const RoundedRectangleBorder(
          borderRadius: TFRadius.mdRadius,
        ),
        children: rooms
            .map(
              (room) => _ChatRoomTile(
                room: room,
                isSelected: room.id == selectedRoomId,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _ChatRoomTile extends ConsumerStatefulWidget {
  final ChatRoom room;

  /// 双栏布局下该会话是否正在右栏打开
  final bool isSelected;

  const _ChatRoomTile({required this.room, this.isSelected = false});

  @override
  ConsumerState<_ChatRoomTile> createState() => _ChatRoomTileState();
}

class _ChatRoomTileState extends ConsumerState<_ChatRoomTile> {
  ChatRoom get room => widget.room;

  Offset? _menuPosition;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final unread = ref.watch(unreadCountProvider(room.id));
    final timeText = room.lastMessageTime != null
        ? _formatRoomTime(room.lastMessageTime!, context)
        : null;
    final preview = room.lastMessage == null && !room.lastMessageRecalled
        ? ''
        : roomPreviewText(room, l10n).trim();
    // 发送状态优先于最后一条消息
    final outgoing = ChatDataService.instance.outgoingStatusFor(room.id);
    // 通知级别决定未读
    final notifyLevel = ChatDataService.instance.roomNotifyLevel(room.id);

    final listTile = ListTile(
      leading: Badge.count(
        count: unread,
        isLabelVisible: unread > 0,
        child: _buildAvatar(context, room),
      ),
      // 选中态
      selected: widget.isSelected,
      selectedTileColor: colorScheme.secondaryContainer.withValues(alpha: 0.55),
      selectedColor: colorScheme.onSecondaryContainer,
      shape: const RoundedRectangleBorder(borderRadius: TFRadius.smRadius),
      title: Text(
        room.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: unread > 0 ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: outgoing.failed > 0
          ? Text(
              l10n.chatSendStatusFailed(outgoing.failed),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colorScheme.error,
                fontWeight: FontWeight.w500,
              ),
            )
          : outgoing.pending > 0
          ? Text(
              l10n.chatSendStatusPending,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colorScheme.primary),
            )
          : preview.isEmpty
          ? null
          : Text(
              preview,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: unread > 0
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
              ),
            ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (notifyLevel == 2 || (notifyLevel == 1 && unread > 0))
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Icon(
                notifyLevel == 2
                    ? Icons.notifications_off_outlined
                    : Icons.alternate_email,
                size: 14,
                color: notifyLevel == 1 && unread > 0
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          if (timeText != null)
            Text(
              timeText,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
      onTap: () async {
        final target = '/chat/${room.id}';
        final router = GoRouter.of(context);
        final from = GoRouterState.of(context).uri.toString();
        talker.info('chat list tap: $from -> $target');
        dismissChatShellOverlays();
        context.go(target);
        if (!kDebugMode) return;
        await Future<void>.delayed(const Duration(milliseconds: 400));
        if (!mounted) {
          talker.info('chat list tap: navigated away, ok');
          return;
        }
        talker.warning(
          'chat list tap did not navigate: still at '
          '${router.routerDelegate.currentConfiguration.uri} (wanted $target)',
        );
      },
    );

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onSecondaryTapDown: (details) => _menuPosition = details.globalPosition,
      onSecondaryTap: () => _showContextMenu(context),
      onLongPressStart: (details) {
        _menuPosition = details.globalPosition;
        _showContextMenu(context);
      },
      child: listTile,
    );
  }

  void _showContextMenu(BuildContext context) {
    final position = _menuPosition;
    if (position == null) return;
    final l10n = AppLocalizations.of(context)!;
    Haptics.medium();
    showAppContextMenu(
      context,
      globalPosition: position,
      items: [
        AppContextMenuItem(
          label: room.isPinned ? l10n.chatListUnpinRoom : l10n.chatListPinRoom,
          icon: Symbols.push_pin,
          onSelected: _togglePin,
        ),
        AppContextMenuItem(
          label: l10n.chatListClearLocalData,
          icon: Symbols.delete_forever,
          destructive: true,
          onSelected: _clearLocalData,
        ),
      ],
    );
  }

  Future<void> _togglePin() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final snackbar = TouchFishSnackbarService.instance;

    try {
      final newPinState = !room.isPinned;
      final success = await ChatDataService.instance.updateRoomPinState(
        room.id,
        newPinState,
      );

      if (success) {
        snackbar.showSuccess(
          newPinState ? l10n.chatRoomPinned : l10n.chatRoomUnpinned,
        );
      } else {
        snackbar.showError(l10n.commonFailedOperation);
      }
    } catch (e) {
      snackbar.showError('${l10n.commonFailedOperation}: $e');
    }
  }

  Future<void> _clearLocalData() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final snackbar = TouchFishSnackbarService.instance;

    try {
      // 确认对话框
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.chatListClearLocalData),
          content: Text(l10n.chatListClearLocalDataHint),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.chatListClearLocalDataCancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: Text(l10n.chatListClearLocalDataConfirm),
            ),
          ],
        ),
      );

      if (confirmed != true) return;

      // 清除本地缓存
      await ChatDataService.instance.clearRoomLocalData(room.id);

      snackbar.showSuccess(l10n.chatListClearLocalDataSuccess);
    } catch (e) {
      snackbar.showError('${l10n.commonFailedOperation}: $e');
    }
  }

  Widget _buildAvatar(BuildContext context, ChatRoom room) {
    final colorScheme = Theme.of(context).colorScheme;

    final avatar = CircleAvatar(
      backgroundColor: colorScheme.primaryContainer,
      backgroundImage: room.avatar != null
          ? resizedImageProvider(
              NetworkImage(room.avatar!),
              MediaQuery.of(context).devicePixelRatio,
              width: 40,
              height: 40,
            )
          : null,
      child: room.avatar == null
          ? Icon(
              room.type == ChatType.direct ? Icons.person : Icons.group,
              color: colorScheme.onPrimaryContainer,
            )
          : null,
    );

    // 仅私聊展示对方在线点；群聊无单一 uid。
    if (room.type != ChatType.direct) return avatar;
    final peerUid = int.tryParse(room.id.replaceFirst('U', ''));
    return OnlineAvatarBadge(uid: peerUid, radius: 20, child: avatar);
  }
}

final DateFormat _roomTimeFormat = DateFormat('HH:mm');
final DateFormat _roomDateFormat = DateFormat('MM/dd');
final Map<String, DateFormat> _roomWeekdayFormats = {};

String _formatRoomTime(DateTime time, BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final local = time.toLocal();
  final now = DateTime.now();
  final today = DateTime.utc(now.year, now.month, now.day);
  final messageDay = DateTime.utc(local.year, local.month, local.day);
  // 按自然日比较
  final dayDiff = today.difference(messageDay).inDays;

  if (dayDiff <= 0) {
    // 今天显示时间
    return _roomTimeFormat.format(local);
  } else if (dayDiff == 1) {
    // 昨天就是昨天
    return l10n.chatYesterday;
  } else if (dayDiff < 7) {
    // 一周内显示星期
    final locale = Localizations.localeOf(context);
    final dateLocale = locale.languageCode == 'och' ? 'zh' : locale.toString();
    final weekday = _roomWeekdayFormats.putIfAbsent(
      dateLocale,
      () => DateFormat.E(dateLocale),
    );
    return weekday.format(local);
  } else {
    // 超过一周显示日期
    return _roomDateFormat.format(local);
  }
}
