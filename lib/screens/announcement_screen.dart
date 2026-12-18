import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
import '../models/announcement_model.dart';
import '../models/notification_model.dart';
import '../routes/app_routes.dart';
import '../services/api/tf_api_client.dart';
import '../services/auth_state.dart';
import '../services/notification_service.dart';
import '../models/settings_service.dart';
import '../services/snackbar_service.dart';
import '../utils/format.dart';
import '../utils/talker.dart';
import '../widgets/admin_ui.dart';
import '../widgets/markdown_renderer.dart';
import '../widgets/app_context_menu.dart';
import '../widgets/ui/skeleton.dart';
import '../widgets/text_entry_dialog.dart';

class AnnouncementScreen extends StatefulWidget {
  const AnnouncementScreen({super.key});

  @override
  State<AnnouncementScreen> createState() => _AnnouncementScreenState();
}

class _AnnouncementScreenState extends State<AnnouncementScreen> {
  static const _refreshCoalesceWindow = Duration(seconds: 2);

  List<Announcement>? _announcements;
  bool _isLoading = true;
  String? _error;
  final _notificationService = NotificationService.instance;

  /// 公告类通知去重
  final Set<String> _seenNotificationKeys = {};
  Timer? _coalesceTimer;

  GoRouter? _router;
  String? _lastLocation;
  bool _routerAttached = false;

  @override
  void initState() {
    super.initState();
    _notificationService.addListener(_onNotificationsChanged);
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routerAttached) return;
    _routerAttached = true;
    try {
      _router = GoRouter.of(context);
      _router!.routerDelegate.addListener(_onRouteChanged);
    } catch (e) {
      talker.debug('AnnouncementScreen: attach router listener failed', e);
    }
  }

  @override
  void dispose() {
    _coalesceTimer?.cancel();
    _coalesceTimer = null;
    _router?.routerDelegate.removeListener(_onRouteChanged);
    _notificationService.removeListener(_onNotificationsChanged);
    super.dispose();
  }

  /// 底部导航切回公告页
  void _onRouteChanged() {
    final router = _router;
    if (router == null) return;
    final loc = router.routerDelegate.currentConfiguration.uri.path;
    final enteredAnnouncement =
        loc == AppRoutes.announcement && _lastLocation != AppRoutes.announcement;
    _lastLocation = loc;
    if (enteredAnnouncement && mounted) _load(showLoading: false);
  }

  void _onNotificationsChanged() {
    if (!mounted) return;
    final notifs = _notificationService.announcementNotifications;
    var hasFresh = false;
    for (final n in notifs) {
      if (!_seenNotificationKeys.contains(n.identityKey)) hasFresh = true;
      _seenNotificationKeys.add(n.identityKey);
    }
    if (hasFresh && _announcements != null) {
      _coalesceTimer?.cancel();
      _coalesceTimer = Timer(_refreshCoalesceWindow, () {
        if (mounted) _load(showLoading: false);
      });
    }
    setState(() {});
  }

  int get _badgeCount => _notificationService.announcementUnreadCount;

  /// 拉取公告列表
  Future<void> _load({bool showLoading = true}) async {
    setState(() {
      if (showLoading) _isLoading = true;
      _error = null;
    });
    try {
      final list = await TfApiClient.instance.getAnnouncements();
      await _resolveSenderNames(list);
      if (!mounted) return;
      setState(() {
        _announcements = list;
        _isLoading = false;
        _seenNotificationKeys.addAll(
          _notificationService.announcementNotifications.map(
            (n) => n.identityKey,
          ),
        );
      });
    } catch (e) {
      talker.error('AnnouncementScreen: load failed', e);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        // 静默刷新失败时保留旧内容
        if (_announcements == null) _error = 'loadFailed';
      });
    }
  }

  Future<void> _resolveSenderNames(List<Announcement> list) async {
    final uids = list.map((a) => a.sender).toSet().toList();
    final nameMap = <int, String>{};
    // 分批拉取
    const batchSize = 5;
    for (var i = 0; i < uids.length; i += batchSize) {
      final batch = uids.skip(i).take(batchSize);
      final profiles = await Future.wait(
        batch.map((uid) => TfApiClient.instance.getUserByUid(uid)),
      );
      for (final p in profiles) {
        if (p == null) continue;
        final id = int.tryParse(p.uid);
        if (id != null) nameMap[id] = p.username;
      }
    }
    // 按下标写回
    for (var i = 0; i < list.length; i++) {
      final name = nameMap[list[i].sender];
      if (name != null) list[i] = list[i].copyWith(senderName: name);
    }
  }

  bool get _isAdmin => AuthState.instance.currentUser?.hasAdminAccess ?? false;

  Future<void> _showCreateDialog() async {
    final l10n = AppLocalizations.of(context)!;
    // 输入框用 TextEntryDialog 自带的控制器：这里手工 dispose 会在弹窗退场
    // 动画还没结束时把仍挂在 TextField 上的控制器销毁。
    final content = await showDialog<String>(
      context: context,
      builder: (_) => TextEntryDialog(
        title: l10n.announcementCreate,
        hintText: l10n.announcementCreateHint,
        cancelLabel: l10n.cancel,
        confirmLabel: l10n.confirm,
        icon: Icons.campaign,
        maxLines: 5,
        allowEmpty: true,
      ),
    );
    if (content == null || !mounted) return;
    if (content.isEmpty) {
      TouchFishSnackbarService.instance.show(l10n.announcementCreateEmpty);
      return;
    }
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    if (uid == null || password == null) return;
    final success = await TfApiClient.instance.createAnnouncement(
      uid,
      password,
      content,
    );
    if (mounted) {
      TouchFishSnackbarService.instance.show(
        success
            ? l10n.announcementCreateSuccess
            : l10n.announcementCreateFailed,
      );
      if (success) _load();
    }
  }

  Future<void> _showEditDialog(Announcement a) async {
    final l10n = AppLocalizations.of(context)!;
    final content = await showDialog<String>(
      context: context,
      builder: (_) => TextEntryDialog(
        title: l10n.announcementEdit,
        hintText: l10n.announcementEditHint,
        cancelLabel: l10n.cancel,
        confirmLabel: l10n.confirm,
        icon: Icons.edit,
        initialValue: a.content,
        maxLines: 5,
        allowEmpty: true,
      ),
    );
    if (content == null || !mounted) return;
    if (content.isEmpty) {
      TouchFishSnackbarService.instance.show(l10n.announcementEditEmpty);
      return;
    }
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    if (uid == null || password == null) return;
    final success = await TfApiClient.instance.editAnnouncement(
      uid,
      password,
      a.timeStamp,
      content,
    );
    if (mounted) {
      TouchFishSnackbarService.instance.show(
        success ? l10n.announcementEditSuccess : l10n.announcementEditFailed,
      );
      if (success) _load();
    }
  }

  Future<void> _confirmDelete(Announcement a) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAdminConfirmDialog(
      context,
      title: l10n.announcementDelete,
      message: l10n.announcementDeleteConfirm,
      content: Text(
        a.content,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      confirmLabel: l10n.confirm,
      icon: Icons.delete_outline,
      destructive: true,
    );
    if (!confirmed) return;

    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    if (uid == null || password == null) return;
    final success = await TfApiClient.instance.deleteAnnouncement(
      uid,
      password,
      a.timeStamp,
    );
    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      TouchFishSnackbarService.instance.show(
        success
            ? l10n.announcementDeleteSuccess
            : l10n.announcementDeleteFailed,
      );
      if (success) _load();
    }
  }

  Future<void> _showNotificationList() async {
    final l10n = AppLocalizations.of(context)!;
    // 打开时补
    unawaited(NotificationService.instance.fetchNotifications());
    // 真正关闭后再标记
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AnnouncementNotificationSheet(l10n: l10n),
    );
    _notificationService.markAnnouncementRead();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final badgeCount = _badgeCount;
    final colorScheme = Theme.of(context).colorScheme;

    return AdminPageScaffold(
      title: l10n.announcementTitle,
      maxWidth: 720,
      actions: [
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              tooltip: l10n.notificationTabNotifications,
              onPressed: _showNotificationList,
            ),
            if (badgeCount > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.error,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 14,
                  ),
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colorScheme.onError,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ],
      floatingActionButton: _isAdmin
          ? FloatingActionButton(
              heroTag: 'announcement-fab',
              onPressed: _showCreateDialog,
              child: const Icon(Icons.add),
            )
          : null,
      body: _buildAnnouncementList(l10n),
    );
  }

  Widget _buildAnnouncementList(AppLocalizations l10n) {
    if (_isLoading) {
      // 与列表同构的骨架
      return const ListSkeleton(itemCount: 5);
    }
    final list = _announcements ?? const <Announcement>[];
    return RefreshIndicator(
      onRefresh: _load,
      child: _error != null
          ? AdminErrorState(
              message: l10n.announcementLoadFailed,
              onRetry: _load,
            )
          : list.isEmpty
          ? AdminEmptyState(
              message: l10n.announcementNoAnnouncements,
              icon: Icons.campaign_outlined,
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: list.length,
              itemBuilder: (context, index) => _AnnouncementCard(
                announcement: list[index],
                isAdmin: _isAdmin,
                onEdit: () => _showEditDialog(list[index]),
                onDelete: () => _confirmDelete(list[index]),
              ),
            ),
    );
  }
}

class _AnnouncementNotificationSheet extends StatelessWidget {
  final AppLocalizations l10n;

  const _AnnouncementNotificationSheet({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // 通知可能在弹层打开后才补拉完成
    return ListenableBuilder(
      listenable: NotificationService.instance,
      builder: (context, _) {
        final notifs = NotificationService.instance.announcementNotifications;
        final isLoading = NotificationService.instance.isLoading;

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  top: 16,
                  left: 20,
                  right: 16,
                  bottom: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.notificationTabNotifications,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.5,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: colorScheme.onSurface),
                      onPressed: () => Navigator.pop(context),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(36, 36),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : notifs.isEmpty
                    ? AdminEmptyState(
                        message: l10n.notificationEmpty,
                        icon: Icons.notifications_none,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        itemCount: notifs.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          return _AnnouncementNotificationCard(
                            notification: notifs[index],
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final Announcement announcement;
  final bool isAdmin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AnnouncementCard({
    required this.announcement,
    required this.isAdmin,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final senderLabel =
        announcement.senderName ??
        l10n.announcementSenderFallback('${announcement.sender}');
    final timeLabel = _formatAnnouncementTime(announcement.dateTime);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.campaign_outlined,
                  size: 24,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        senderLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        timeLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isAdmin) ...[
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: l10n.announcementEdit,
                    iconSize: 18,
                    onPressed: onEdit,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      color: theme.colorScheme.error,
                    ),
                    tooltip: l10n.announcementDelete,
                    iconSize: 18,
                    onPressed: onDelete,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            if (SettingsService.instance.getValue<bool>(
              'enableMarkdownRendering',
              true,
            ))
              MarkdownRenderer(data: announcement.content, selectable: true)
            else
              SelectableText(
                announcement.content,
                contextMenuBuilder: buildAppSelectableTextContextMenu,
              ),
          ],
        ),
      ),
    );
  }
}

class _AnnouncementNotificationCard extends StatelessWidget {
  final NotificationInfo notification;

  const _AnnouncementNotificationCard({required this.notification});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeLabel = _formatAnnouncementTime(notification.dateTime);
    final isEdited = notification.event == 'announcement.edited';
    final isDeleted = notification.event == 'announcement.deleted';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isDeleted
                      ? Icons.delete_outline
                      : isEdited
                      ? Icons.edit_notifications
                      : Icons.campaign,
                  size: 16,
                  color: isDeleted
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    notification.title,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: isDeleted
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary,
                    ),
                  ),
                ),
                Text(
                  timeLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(notification.content, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

String _formatAnnouncementTime(DateTime dt) => formatDateTime(dt);
