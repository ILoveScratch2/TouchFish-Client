import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/app_localizations.dart';
import '../models/app_notification.dart';
import '../models/notification_category.dart';
import '../models/notification_model.dart';
import '../routes/app_routes.dart';
import '../services/notification_service.dart';
import '../services/snackbar_service.dart';
import '../theme/tokens.dart';
import '../utils/format.dart';
import '../widgets/ui/empty_state.dart';
import '../widgets/ui/error_state.dart';
import '../widgets/ui/loading_indicator.dart';
import '../widgets/ui/page_backdrop.dart';
import '../widgets/ui/refreshable.dart';

/// 通知中心分类。
///
/// 顺序即页面顶部 Tab 顺序；第一项「重点」是默认落地的第一屏，
/// 只展示需要优先关注的通知，避免公告/工单回执等常规通知淹没重点。
enum NotificationFilter {
  priority,
  all,
  system,
  forum,
  friend,
  group,
  ticket,
  announcement,
}

/// 通知中心
/// 独立页面
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  bool _markingAll = false;

  /// 触底补拉更早通知的距离
  static const double _loadMoreThreshold = 320;

  final ScrollController _scrollController = ScrollController();

  late final TabController _tabController = TabController(
    length: NotificationFilter.values.length,
    vsync: this,
  );

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  NotificationFilter get _filter =>
      NotificationFilter.values[_tabController.index];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _tabController.addListener(_onTabChanged);
    // 打开时补拉
    unawaited(NotificationService.instance.fetchNotifications());
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!mounted) return;
    // 切换分类后回到列表顶部，避免沿用上一个分类的滚动位置
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    setState(() {});
  }

  void _selectFilter(NotificationFilter filter) {
    if (_tabController.index == filter.index) return;
    _tabController.animateTo(filter.index);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.maxScrollExtent <= 0) return;
    if (position.pixels < position.maxScrollExtent - _loadMoreThreshold) {
      return;
    }
    // 服务端内部有并发保护（_loadingMore）
    unawaited(NotificationService.instance.loadMoreNotifications());
  }

  List<NotificationInfo> _source(NotificationFilter filter) {
    final service = NotificationService.instance;
    switch (filter) {
      case NotificationFilter.priority:
        return service.priorityNotifications;
      case NotificationFilter.all:
        return service.allNotifications;
      case NotificationFilter.system:
        return service.systemNotifications;
      case NotificationFilter.forum:
        return service.forumNotifications;
      case NotificationFilter.friend:
        return service.friendNotifications;
      case NotificationFilter.group:
        return service.groupNotifications;
      case NotificationFilter.ticket:
        return service.ticketNotifications;
      case NotificationFilter.announcement:
        return service.announcementNotifications;
    }
  }

  int _countFor(NotificationFilter filter) => _source(filter).length;

  Future<void> _openNotification(NotificationInfo notification) async {
    final service = NotificationService.instance;
    if (notification.readAt == null) {
      unawaited(service.markReadFor(notification));
    }
    final route = AppNotification.routeFor(notification);
    if (!mounted) return;
    // 通知中心本身是页面，直接跳目标页即可
    if (route.isNotEmpty && route != AppRoutes.account) {
      GoRouter.of(context).push(route);
    }
  }

  /// 长按通知
  Future<void> _showNotificationActions(NotificationInfo notif) async {
    final l10n = AppLocalizations.of(context)!;
    final delete = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Symbols.delete_outline),
              title: Text(l10n.notificationDelete),
              onTap: () => Navigator.pop(sheetContext, true),
            ),
          ],
        ),
      ),
    );
    if (delete == true) await _deleteNotification(notif);
  }

  Future<void> _markAllRead() async {
    final l10n = AppLocalizations.of(context)!;
    final service = NotificationService.instance;
    final filter = _filter;
    final pending = _source(filter).where((n) => n.readAt == null).length;
    if (mounted) setState(() => _markingAll = true);
    try {
      final bool success;
      switch (filter) {
        case NotificationFilter.priority:
          success = await service.markPriorityRead();
        case NotificationFilter.all:
          // 服务端整表标记
          success = await service.markAllRead();
        case NotificationFilter.system:
          success = await service.markSystemRead();
        case NotificationFilter.forum:
          success = await service.markForumRead();
        case NotificationFilter.friend:
          success = await service.markFriendRead();
        case NotificationFilter.group:
          success = await service.markGroupRead();
        case NotificationFilter.ticket:
          success = await service.markTicketRead();
        case NotificationFilter.announcement:
          success = await service.markAnnouncementRead();
      }
      if (!success && (filter == NotificationFilter.all || pending > 0)) {
        TouchFishSnackbarService.instance.show(
          l10n.notificationMarkAllReadFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _markingAll = false);
    }
  }

  void _goBack() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    // 直接进页面时没有可返回的栈
    context.go(AppRoutes.account);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: NotificationService.instance,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context)!;
        final theme = Theme.of(context);
        final service = NotificationService.instance;
        final filter = _filter;
        final notifs = _source(filter);
        final unread = notifs.where((n) => n.readAt == null).length;
        final all = service.allNotifications;
        final canMarkAllRead = filter == NotificationFilter.all
            ? unread > 0 || service.unreadCount > 0
            : unread > 0;

        // 页面没有卡片托底，背景图模式下与管理页同款补一层整页叠加，
        // 否则列表项会直接浮在壁纸上。
        return TFPageBackdrop(
          child: Scaffold(
            appBar: AppBar(
              title: Text(l10n.notificationTitle),
              leading: IconButton(
                icon: const Icon(Symbols.arrow_back),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: _goBack,
              ),
              actions: [
                if (canMarkAllRead)
                  TextButton(
                    onPressed: _markingAll ? null : _markAllRead,
                    child: _markingAll
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.notificationMarkAllRead),
                  ),
                IconButton(
                  tooltip: l10n.refresh,
                  icon: const Icon(Symbols.refresh),
                  onPressed: () => unawaited(
                    NotificationService.instance.fetchNotifications(),
                  ),
                ),
                const SizedBox(width: TFSpace.xs),
              ],
              bottom: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  for (final value in NotificationFilter.values)
                    _buildTab(value),
                ],
              ),
            ),
            body: Column(
              children: [
                if (notifs.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      TFSpace.lg,
                      TFSpace.md,
                      TFSpace.lg,
                      TFSpace.xs,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.notificationSummary(notifs.length, unread),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: service.isLoading && notifs.isEmpty
                      ? const LoadingIndicator()
                      : service.error != null && notifs.isEmpty
                      ? ErrorState(
                          title: l10n.commonLoadFailed,
                          onRetry: () =>
                              NotificationService.instance.forceRefresh(),
                          retryLabel: l10n.retry,
                        )
                      : notifs.isEmpty
                      ? _buildEmptyState(context, filter, all.isEmpty)
                      : _buildList(context, filter, notifs, all),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Tab _buildTab(NotificationFilter filter) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final count = _countFor(filter);
    final selected = _tabController.index == filter.index;
    final foreground = selected
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;
    final labelStyle = theme.textTheme.titleSmall?.copyWith(
      color: foreground,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
    );
    return Tab(
      height: 44,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_labelFor(l10n, filter), style: labelStyle),
          if (count > 0) ...[
            const SizedBox(width: 6),
            Text(
              '$count',
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground.withValues(alpha: 0.8),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _labelFor(AppLocalizations l10n, NotificationFilter filter) {
    switch (filter) {
      case NotificationFilter.priority:
        return l10n.notificationFilterImportant;
      case NotificationFilter.all:
        return l10n.notificationFilterAll;
      case NotificationFilter.system:
        return l10n.notificationFilterSystem;
      case NotificationFilter.forum:
        return l10n.notificationFilterForum;
      case NotificationFilter.friend:
        return l10n.notificationFilterFriend;
      case NotificationFilter.group:
        return l10n.notificationFilterGroup;
      case NotificationFilter.ticket:
        return l10n.notificationFilterTicket;
      case NotificationFilter.announcement:
        return l10n.notificationTabAnnouncements;
    }
  }

  Widget _buildEmptyState(
    BuildContext context,
    NotificationFilter filter,
    bool allEmpty,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final Widget empty;
    if (filter == NotificationFilter.priority && !allEmpty) {
      empty = EmptyState(
        icon: Symbols.notifications_active,
        title: l10n.notificationPriorityEmpty,
        description: l10n.notificationPriorityEmptyHint,
        action: FilledButton.tonal(
          onPressed: () => _selectFilter(NotificationFilter.all),
          child: Text(l10n.notificationViewAll),
        ),
      );
    } else {
      empty = EmptyState(
        icon: filter == NotificationFilter.priority
            ? Symbols.notifications_off
            : _iconForFilter(filter),
        title: l10n.notificationEmpty,
        description: l10n.notificationEmptyDescription,
      );
    }
    return RefreshIndicator(
      onRefresh: () => NotificationService.instance.forceRefresh(),
      child: ScrollableFill(child: empty),
    );
  }

  Widget _buildList(
    BuildContext context,
    NotificationFilter filter,
    List<NotificationInfo> notifs,
    List<NotificationInfo> all,
  ) {
    final service = NotificationService.instance;
    final otherCount = filter == NotificationFilter.priority
        ? all.where((n) => !n.isPriority).length
        : 0;

    return RefreshIndicator(
      onRefresh: () => service.forceRefresh(),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: TFSpace.xs, bottom: TFSpace.xl),
        itemCount: notifs.length + 1,
        separatorBuilder: (context, index) {
          if (index >= notifs.length - 1) return const SizedBox.shrink();
          return const Divider(height: 1, indent: 72);
        },
        itemBuilder: (context, index) {
          if (index >= notifs.length) {
            return _buildListFooter(
              context,
              filter: filter,
              otherCount: otherCount,
            );
          }
          final notif = notifs[index];
          return _NotificationTile(
            notification: notif,
            onTap: () => _openNotification(notif),
            onLongPress: () => _showNotificationActions(notif),
            confirmDismiss: () => _deleteNotification(notif),
          );
        },
      ),
    );
  }

  /// 列表底部
  Widget _buildListFooter(
    BuildContext context, {
    required NotificationFilter filter,
    required int otherCount,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final service = NotificationService.instance;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final children = <Widget>[];

    if (filter == NotificationFilter.priority && otherCount > 0) {
      children.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(
            TFSpace.lg,
            TFSpace.md,
            TFSpace.lg,
            TFSpace.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.notificationPriorityMore(otherCount),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _selectFilter(NotificationFilter.all),
                child: Text(l10n.notificationViewAll),
              ),
            ],
          ),
        ),
      );
    }

    if (service.isLoadingMore) {
      children.add(const InlineLoadingIndicator());
    } else if (!service.hasMore) {
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: TFSpace.xl),
          child: Center(
            child: Text(
              l10n.notificationNoMore,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  Future<bool> _deleteNotification(NotificationInfo notification) async {
    final l10n = AppLocalizations.of(context)!;
    if (notification.locked) {
      // 处罚未撤销/未到期前不准 rm -rf
      TouchFishSnackbarService.instance.show(l10n.punishmentNoticeLocked);
      return false;
    }
    final success = await NotificationService.instance.deleteFor(notification);
    TouchFishSnackbarService.instance.show(
      success ? l10n.notificationDeleted : l10n.notificationDeleteFailed,
    );
    return success;
  }

  static IconData _iconForFilter(NotificationFilter filter) {
    switch (filter) {
      case NotificationFilter.priority:
        return Symbols.notifications_active;
      case NotificationFilter.all:
        return Symbols.notifications;
      case NotificationFilter.system:
        return Symbols.shield;
      case NotificationFilter.forum:
        return Symbols.forum;
      case NotificationFilter.friend:
        return Symbols.person_add;
      case NotificationFilter.group:
        return Symbols.group;
      case NotificationFilter.ticket:
        return Symbols.support_agent;
      case NotificationFilter.announcement:
        return Symbols.campaign;
    }
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationInfo notification;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final Future<bool> Function() confirmDismiss;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onLongPress,
    required this.confirmDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final unread = notification.readAt == null;
    final timeLabel = _formatRelativeTime(context, notification.dateTime);
    final dangerous =
        notification.isPunishmentEvent || notification.isAuthEvent;

    final icon = _iconFor(notification);
    final accentBackground = dangerous
        ? colorScheme.errorContainer
        : colorScheme.secondaryContainer;
    final accentForeground = dangerous
        ? colorScheme.onErrorContainer
        : colorScheme.onSecondaryContainer;
    final category = _categoryLabel(l10n, notification);
    final hasContent = notification.content.trim().isNotEmpty;
    final unreadTint = colorScheme.primary.withValues(
      alpha: theme.brightness == Brightness.dark ? 0.10 : 0.05,
    );

    return Dismissible(
      key: ValueKey('notification-${notification.id}'),
      direction: DismissDirection.endToStart,
      background: _DeleteBackground(label: l10n.notificationSwipeToDelete),
      confirmDismiss: (_) => confirmDismiss(),
      child: Semantics(
        onDismiss: () {
          unawaited(confirmDismiss());
        },
        child: Material(
          color: unread ? unreadTint : Colors.transparent,
          child: ListTile(
            onTap: onTap,
            onLongPress: onLongPress,
            isThreeLine: hasContent,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: TFSpace.lg,
              vertical: TFSpace.xs,
            ),
            leading: CircleAvatar(
              radius: TFSize.avatarMd / 2,
              backgroundColor: accentBackground,
              foregroundColor: accentForeground,
              child: Icon(icon, size: TFSize.iconMd),
            ),
            title: Text(
              notification.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasContent)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      notification.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: TFSpace.xs,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      category,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: unread
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '·',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      timeLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (notification.locked) ...[
                      const SizedBox(width: TFSpace.xs),
                      Icon(
                        Symbols.lock,
                        size: TFSize.iconXs,
                        color: colorScheme.error,
                      ),
                      Text(
                        l10n.notificationLockedBadge,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            trailing: unread
                ? Semantics(
                    label: l10n.notificationUnreadBadge,
                    child: Container(
                      key: ValueKey('notification-unread-${notification.id}'),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }

  static IconData _iconFor(NotificationInfo notification) {
    if (notification.isFriendEvent) return Symbols.person_add;
    if (notification.isForumEvent) return Symbols.forum;
    if (notification.isGroupEvent) return Symbols.group;
    if (notification.isTicketEvent) return Symbols.support_agent;
    if (notification.isAnnouncementEvent) return Symbols.campaign;
    if (notification.isPunishmentEvent) return Symbols.gavel;
    if (notification.isAuthEvent || notification.event == 'session_replaced') {
      return Symbols.shield;
    }
    return Symbols.notifications;
  }

  static String _categoryLabel(AppLocalizations l10n, NotificationInfo n) {
    switch (n.category) {
      case NotificationCategory.friend:
        return l10n.notificationFilterFriend;
      case NotificationCategory.forum:
        return l10n.notificationFilterForum;
      case NotificationCategory.group:
        return l10n.notificationFilterGroup;
      case NotificationCategory.ticket:
        return l10n.notificationFilterTicket;
      case NotificationCategory.announcement:
        return l10n.notificationTabAnnouncements;
      case NotificationCategory.system:
        if (n.isPunishmentEvent) return l10n.punishmentTitle;
        return l10n.notificationFilterSystem;
    }
  }

  static String _formatRelativeTime(BuildContext context, DateTime dt) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.isNegative || diff.inMinutes < 1) return l10n.timeJustNow;
    if (diff.inMinutes < 60) return l10n.timeMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.timeHoursAgo(diff.inHours);
    if (diff.inDays == 1) return l10n.timeYesterday;
    if (diff.inDays < 7) return l10n.timeDaysAgo(diff.inDays);
    return formatDateTime(dt, pattern: 'yyyy-MM-dd');
  }
}

/// 左滑删除背景（M3 全宽 errorContainer）
class _DeleteBackground extends StatelessWidget {
  final String label;

  const _DeleteBackground({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      color: colorScheme.errorContainer,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: TFSpace.xl),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Symbols.delete_outline,
            size: TFSize.iconMd,
            color: colorScheme.onErrorContainer,
          ),
          const SizedBox(width: TFSpace.sm),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.onErrorContainer,
            ),
          ),
        ],
      ),
    );
  }
}
