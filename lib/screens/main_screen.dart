import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../models/app_state.dart';
import '../services/auth_state.dart';
import '../services/chat_data_service.dart';
import '../services/forum_pending_service.dart';
import '../services/feature_flags.dart';
import '../services/notification_service.dart';
import '../services/ticket_inbox_service.dart';
import '../models/settings_service.dart';
import '../theme/tokens.dart';
import '../utils/haptics.dart';
import '../utils/wide_screen_helper.dart';
import '../widgets/app_alert_dialog.dart' show isDesktopWindowed;
import '../widgets/command_palette.dart';
import '../widgets/ui/glass_surface.dart';
import '../widgets/ui/page_backdrop.dart';

class MainScreen extends StatefulWidget {
  final Widget child;
  final ValueChanged<int>? onBranchSelected;

  const MainScreen({super.key, required this.child, this.onBranchSelected});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final _notificationService = NotificationService.instance;
  final _forumPendingService = ForumPendingService.instance;
  final _ticketInboxService = TicketInboxService.instance;
  final _chatDataService = ChatDataService.instance;

  /// 宽/窄布局分支切换时 widget.child 会 reload，显然这是 sb 设计，我们需要用 GlobalKey 保住状态。
  final _childKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _notificationService.addListener(_onNotificationsChanged);
    _forumPendingService.addListener(_onNotificationsChanged);
    _ticketInboxService.addListener(_onNotificationsChanged);
    _chatDataService.addListener(_onNotificationsChanged);
  }

  @override
  void dispose() {
    _notificationService.removeListener(_onNotificationsChanged);
    _forumPendingService.removeListener(_onNotificationsChanged);
    _ticketInboxService.removeListener(_onNotificationsChanged);
    _chatDataService.removeListener(_onNotificationsChanged);
    super.dispose();
  }

  void _onNotificationsChanged() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  int get _announcementBadgeCount =>
      _notificationService.announcementUnreadCount;

  int get _chatBadgeCount => _chatDataService.totalUnreadCount;

  int get _adminBadgeCount =>
      _forumPendingService.pendingCount + _ticketInboxService.pendingCount;

  int get _forumBadgeCount => _notificationService.forumUnreadCount;

  int _getCurrentIndex(
    BuildContext context,
    List<_NavDestinationConfig> destinations,
  ) {
    final String location = GoRouterState.of(context).uri.toString();
    final index = destinations.indexWhere(
      (destination) => _matchesLocation(location, destination.route),
    );
    return index >= 0 ? index : 0;
  }

  /// 依据当前路由判断是否隐藏底部导航
  bool _hidesBottomNav(BuildContext context) =>
      AppRoutes.isSubPageNavigation(GoRouterState.of(context).uri.path);

  bool _matchesLocation(String location, String route) {
    if (route == AppRoutes.chat) {
      return location == AppRoutes.main ||
          location == AppRoutes.chat ||
          location.startsWith('${AppRoutes.chat}/');
    }
    return location == route || location.startsWith('$route/');
  }

  List<_NavDestinationConfig> _buildDestinations(AppLocalizations l10n) {
    final flags = FeatureFlags.instance;
    return [
      _NavDestinationConfig(
        route: AppRoutes.chat,
        branchIndex: 0,
        label: l10n.navChat,
        icon: Icons.chat_bubble_outline,
        selectedIcon: Icons.chat_bubble,
      ),
      if (flags.announcement)
        _NavDestinationConfig(
          route: AppRoutes.announcement,
          branchIndex: 1,
          label: l10n.navAnnouncement,
          icon: Icons.campaign_outlined,
          selectedIcon: Icons.campaign,
        ),
      if (flags.forum)
        _NavDestinationConfig(
          route: AppRoutes.forum,
          branchIndex: 2,
          label: l10n.navForum,
          icon: Icons.forum_outlined,
          selectedIcon: Icons.forum,
        ),
      _NavDestinationConfig(
        route: AppRoutes.account,
        branchIndex: 3,
        label: l10n.navAccount,
        icon: Icons.account_circle_outlined,
        selectedIcon: Icons.account_circle,
      ),
      if (AuthState.instance.currentUser?.hasAdminAccess == true)
        _NavDestinationConfig(
          route: AppRoutes.admin,
          branchIndex: 4,
          label: l10n.navAdmin,
          icon: Icons.admin_panel_settings_outlined,
          selectedIcon: Icons.admin_panel_settings,
        ),
    ];
  }

  void _onItemTapped(
    BuildContext context,
    List<_NavDestinationConfig> destinations,
    int index,
  ) {
    if (index < 0 || index >= destinations.length) return;
    final branchIndex = destinations[index].branchIndex;
    Haptics.selection();
    final onBranchSelected = widget.onBranchSelected;
    if (onBranchSelected != null) {
      // 不销毁目标
      //仅切换 IndexedStack 索引
      onBranchSelected(branchIndex);
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
    context.go(destinations[index].route);
  }

  @override
  Widget build(BuildContext context) {
    return _CommandPaletteScope(
      child: AnimatedBuilder(
        animation: Listenable.merge([
          AuthState.instance,
          FeatureFlags.instance,
        ]),
        builder: (context, _) {
          final l10n = AppLocalizations.of(context)!;
          final destinations = _buildDestinations(l10n);
          final selectedIndex = _getCurrentIndex(context, destinations);
          final currentBranch = destinations[selectedIndex].branchIndex;
          final hasBackgroundImage = AppState.instance.hasBackgroundImage;

          // 宽度用 MediaQuery（构建）
          // not LayoutBuilder（布局）
          return Builder(
            builder: (context) {
              final isWide = WideScreenHelper.isWide(context);

              if (isWide) {
                return SafeArea(
                  bottom: false,
                  child: Container(
                    color: hasBackgroundImage
                        ? Colors.transparent
                        : Theme.of(context).colorScheme.surfaceContainer,
                    child: Row(
                      children: [
                        Container(
                          color: hasBackgroundImage
                              ? Theme.of(context).colorScheme.surfaceContainer
                                    .withValues(alpha: 0.55)
                              : Colors.transparent,
                          child: _buildNavRail(
                            destinations,
                            selectedIndex,
                            context,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              if (AuthState.instance.isBanned)
                                MaterialBanner(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: TFSpace.lg,
                                    vertical: TFSpace.sm,
                                  ),
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.errorContainer,
                                  leading: Icon(
                                    Icons.block,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onErrorContainer,
                                  ),
                                  content: Text(
                                    l10n.chatSendFailedBanned,
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onErrorContainer,
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          AuthState.instance.logout(),
                                      child: Text(
                                        l10n.accountLogout,
                                        style: TextStyle(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onErrorContainer,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(TFRadius.md),
                                  ),
                                  child: _buildTabContent(
                                    branchIndex: currentBranch,
                                    selectedIndex: selectedIndex,
                                    isWide: true,
                                    hasBackgroundImage: hasBackgroundImage,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final showBottomNav = !_hidesBottomNav(context);
              final isBanned = AuthState.instance.isBanned;
              return Scaffold(
                body: Column(
                  children: [
                    if (isBanned)
                      MaterialBanner(
                        padding: const EdgeInsets.symmetric(
                          horizontal: TFSpace.lg,
                          vertical: TFSpace.sm,
                        ),
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.errorContainer,
                        leading: Icon(
                          Icons.block,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                        content: Text(
                          l10n.chatSendFailedBanned,
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onErrorContainer,
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => AuthState.instance.logout(),
                            child: Text(
                              l10n.accountLogout,
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    Expanded(
                      child: _buildTabContent(
                        branchIndex: currentBranch,
                        selectedIndex: selectedIndex,
                        isWide: false,
                        hasBackgroundImage: hasBackgroundImage,
                      ),
                    ),
                  ],
                ),
                bottomNavigationBar: showBottomNav
                    ? _buildBottomNav(destinations, selectedIndex, context)
                    : null,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTabContent({
    required int branchIndex,
    required int selectedIndex,
    required bool isWide,
    required bool hasBackgroundImage,
  }) {
    final animated = _TabBlurResolve(
      index: selectedIndex,
      hasBackgroundImage: hasBackgroundImage,
      child: KeyedSubtree(key: _childKey, child: widget.child),
    );

    final needsGround =
        hasBackgroundImage &&
        (branchIndex == 4 || (branchIndex == 0 && !isWide));
    if (!needsGround) return animated;
    final isChatNarrow = branchIndex == 0 && !isWide;
    return TFPageBackdrop(
      blurSigma: isChatNarrow ? 22 : kPageBackdropBlur,
      child: animated,
    );
  }

  Widget _buildNavRail(
    List<_NavDestinationConfig> destinations,
    int selectedIndex,
    BuildContext context,
  ) {
    return NavigationRail(
      backgroundColor: Colors.transparent,
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) =>
          _onItemTapped(context, destinations, index),
      labelType: NavigationRailLabelType.all,
      destinations: [
        for (final destination in destinations)
          NavigationRailDestination(
            icon: _buildNavIcon(context, destination, selectedIndex),
            selectedIcon: _buildNavIcon(
              context,
              destination,
              selectedIndex,
              forceSelected: true,
            ),
            label: Text(destination.label),
          ),
      ],
    );
  }

  Widget _buildNavIcon(
    BuildContext context,
    _NavDestinationConfig destination,
    int selectedIndex, {
    bool forceSelected = false,
  }) {
    final isSelected = forceSelected;
    final icon = Icon(isSelected ? destination.selectedIcon : destination.icon);
    final badgeCount = _badgeCountFor(destination.route);
    if (badgeCount > 0) {
      return Badge(
        label: Text(
          badgeCount > 99 ? '99+' : '$badgeCount',
          style: const TextStyle(fontSize: 10),
        ),
        child: icon,
      );
    }
    return icon;
  }

  int _badgeCountFor(String route) {
    if (route == AppRoutes.chat) return _chatBadgeCount;
    if (route == AppRoutes.announcement) return _announcementBadgeCount;
    if (route == AppRoutes.forum) return _forumBadgeCount;
    if (route == AppRoutes.admin) return _adminBadgeCount;
    return 0;
  }

  Widget _buildBadgedIcon(
    IconData iconData,
    _NavDestinationConfig destination,
  ) {
    final icon = Icon(iconData);
    final badgeCount = _badgeCountFor(destination.route);
    if (badgeCount > 0) {
      return Badge(
        label: Text(
          badgeCount > 99 ? '99+' : '$badgeCount',
          style: const TextStyle(fontSize: 10),
        ),
        child: icon,
      );
    }
    return icon;
  }

  Widget _buildBottomNav(
    List<_NavDestinationConfig> destinations,
    int selectedIndex,
    BuildContext context,
  ) {
    return TFGlassSurface(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(TFRadius.md),
      ),
      blurSigma: 12,
      // 有背景图时降低色调浓度，保持底栏的玻璃透明感
      tintAlpha: AppState.instance.hasBackgroundImage ? 0.55 : 0.8,
      child: NavigationBar(
        backgroundColor: Colors.transparent,
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) =>
            _onItemTapped(context, destinations, index),
        destinations: [
          for (final destination in destinations)
            NavigationDestination(
              icon: _buildBadgedIcon(destination.icon, destination),
              selectedIcon: _buildBadgedIcon(
                destination.selectedIcon,
                destination,
              ),
              label: destination.label,
            ),
        ],
      ),
    );
  }
}

/// 主 Tab 切换时，新页面从模糊中出现
class _TabBlurResolve extends StatefulWidget {
  final int index;
  final bool hasBackgroundImage;
  final Widget child;

  const _TabBlurResolve({
    required this.index,
    required this.hasBackgroundImage,
    required this.child,
  });

  @override
  State<_TabBlurResolve> createState() => _TabBlurResolveState();
}

class _TabBlurResolveState extends State<_TabBlurResolve>
    with SingleTickerProviderStateMixin {
  static const double _blurSigma = 14;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: TFMotion.emphasized,
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: TFMotion.standard,
  );

  @override
  void didUpdateWidget(_TabBlurResolve oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    if (TFMotion.respecting(context, TFMotion.emphasized) == Duration.zero) {
      _controller.value = 1;
      return;
    }
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) {
        final t = _curve.value;
        // 动画结束后直接返回子树
        if (t >= 1) return child!;
        final blurred = Opacity(
          opacity: t,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: _blurSigma * (1 - t),
              sigmaY: _blurSigma * (1 - t),
            ),
            child: child,
          ),
        );
        // 有背景图时不实色底
        if (widget.hasBackgroundImage) return blurred;
        return ColoredBox(
          color: Theme.of(context).colorScheme.surface,
          child: blurred,
        );
      },
      child: widget.child,
    );
  }
}

/// 桌面端全局命令面板快捷键（Ctrl/Cmd+K）
class _CommandPaletteScope extends StatelessWidget {
  final Widget child;

  const _CommandPaletteScope({required this.child});

  @override
  Widget build(BuildContext context) {
    if (!isDesktopWindowed) return child;
    return ListenableBuilder(
      listenable: SettingsService.instance,
      builder: (context, _) {
        if (!commandPaletteEnabled) return child;
        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.keyK, control: true): () =>
                showCommandPalette(context),
            const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () =>
                showCommandPalette(context),
          },
          child: Focus(autofocus: true, child: child),
        );
      },
    );
  }
}

class _NavDestinationConfig {
  final String route;

  /// 对应的 StatefulShellRoute
  final int branchIndex;
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const _NavDestinationConfig({
    required this.route,
    required this.branchIndex,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}
