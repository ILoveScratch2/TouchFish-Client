import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/call_presentation.dart';
import '../utils/talker.dart';
import '../screens/welcome_screen.dart';
import '../screens/login_screen.dart';
import '../screens/permission_onboarding_screen.dart';
import '../screens/battery_optimization_screen.dart';
import '../screens/update_setup_screen.dart';
import '../screens/main_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/tickets_screen.dart';
import '../screens/register_screen.dart';
import '../screens/register_step2_screen.dart';
import '../screens/register_step3_screen.dart';
import '../screens/register_success_screen.dart';
import '../screens/forgot_password_screen.dart';
import '../services/playback_coordinator.dart';
import '../theme/tokens.dart';
import '../screens/change_password_screen.dart';
import 'chat_shell_navigator.dart';
import '../screens/chat_screen.dart';
import '../screens/chat_detail_screen.dart';
import '../screens/announcement_screen.dart';
import '../screens/forum_screen.dart';
import '../screens/forum_section_shell.dart';
import '../screens/forum_detail_screen.dart';
import '../screens/forum_post_detail_screen.dart';
import '../screens/admin_screen.dart';
import '../screens/account_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/pending_forums_screen.dart';
import '../screens/default_assets_screen.dart';
import '../screens/user_profile_screen.dart';
import '../screens/friend_requests_screen.dart';
import '../screens/about_screen.dart';
import '../screens/licenses_screen.dart';
import '../screens/profile_edit_screen.dart';
import '../screens/server_settings_screen.dart';
import '../screens/session_devices_screen.dart';
import '../screens/account_management_screen.dart';
import '../screens/sticker_screens.dart';
import '../screens/forum_search_screen.dart';
import '../screens/group_search_screen.dart';
import '../screens/universal_search_screen.dart';
import '../screens/group_profile_screen.dart';
import '../screens/browser_screen.dart';
import '../screens/browser_history_screen.dart';
import '../screens/call_screen.dart';
import '../l10n/app_localizations.dart';
import '../screens/forward_screen.dart';
import '../models/message_model.dart';
import '../services/auth_state.dart';
import '../services/feature_flags.dart';
import '../widgets/lock_gate.dart';
import '../widgets/session_restore_gate.dart';
import '../utils/wide_screen_helper.dart';

class AppRoutes {
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String main = '/';

  /// 已保存会话恢复期间
  static const String restoringSession = '/restoring';

  static const String chat = '/chat';
  static const String chatDetail = '/chat/:roomId';
  static const String announcement = '/announcement';
  static const String forum = '/forum';
  static const String groupSearch = '/group/search';
  static const String universalSearch = '/search';
  static const String groupProfile = '/group/:gid';
  static const String forward = '/forward';
  static const String account = '/account';
  static const String notifications = '/notifications';
  static const String admin = '/admin';
  static const String adminPendingForums = '/admin/pending-forums';
  static const String adminDefaultAssets = '/admin/default-assets';
  static const String adminServerSettings = '/admin/server-settings';
  static const String adminTickets = '/admin/tickets';
  static const String tickets = '/tickets';
  static const String adminAccountManagement = '/admin/account-management';
  static const String settings = '/settings';
  static const String register = '/register';
  static const String registerStep2 = '/register/step2';
  static const String registerStep3 = '/register/step3';
  static const String registerSuccess = '/register/success';
  static const String forgotPassword = '/forgot-password';
  static const String changePassword = '/change-password';
  static const String userProfile = '/user/:userId';
  static const String friendRequests = '/friends/requests';
  static const String about = '/about';
  static const String licenses = '/licenses';
  static const String profileEdit = '/profile/edit';
  static const String sessionDevices = '/session-devices';
  static const String stickerMarket = '/stickers';
  static const String myStickers = '/stickers/mine';
  static const String browser = '/browser';
  static const String browserHistory = '/browser/history';
  static const String browserBookmarks = '/browser/bookmarks';
  static const String call = '/call';
  static const String permissionOnboarding = '/permissions/onboarding';
  static const String batteryPermission = '/permissions/battery';
  static const String updateSetup = '/updates/setup';

  static String callPath(int peerUid) => '$call/$peerUid';

  static String chatMessagePath(String roomId, ChatMessage message) {
    final mid = message.mid;
    return Uri(
      pathSegments: ['', 'chat', roomId],
      queryParameters: {
        if (mid != null) 'mid': mid.toString(),
        if (mid == null) 'messageId': message.id,
        if (mid == null && message.clientMid != null)
          'clientMid': message.clientMid!,
      },
    ).toString();
  }

  static const _publicPaths = {
    welcome,
    login,
    settings,
    tickets,
    register,
    registerStep2,
    registerStep3,
    registerSuccess,
    forgotPassword,
    about,
    licenses,
    // 权限引导 / 电池优化
    permissionOnboarding,
    batteryPermission,
    // 更新偏好引导
    updateSetup,
  };

  static const List<String> _sectionOrder = [
    main,
    chat,
    announcement,
    forum,
    account,
    admin,
    adminPendingForums,
    adminDefaultAssets,
    adminServerSettings,
    adminAccountManagement,
  ];

  static int? _lastMainSectionIndex;

  static int _sectionIndexOf(String path) {
    for (var i = 0; i < _sectionOrder.length; i++) {
      final route = _sectionOrder[i];
      if (path == route || path.startsWith('$route/')) return i;
    }
    return -1;
  }

  /// 还是文明一点吧
  /// 不要叠加主 Section 切换动画
  /// 神秘 dsv4f 给我 debug 半天，梁文锋你死定了过拟合这么严重的 fw ds
  static bool isSubPageNavigation(String path) {
    // 聊天页面内的导航
    if (path.startsWith('/chat/') && path != '/chat') {
      return true;
    }
    // 论坛页面内的导航
    if (path.startsWith('/forum/') && path != '/forum') {
      return true;
    }
    return false;
  }

  static Page<void> _mainSectionPage(
    BuildContext context,
    GoRouterState state,
    Widget child,
  ) {
    final path = state.uri.path;

    if (isSubPageNavigation(path)) {
      return NoTransitionPage<void>(key: state.pageKey, child: child);
    }

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final currentIndex = _sectionIndexOf(path);
    final lastIndex = _lastMainSectionIndex;
    final isForward = lastIndex == null || currentIndex >= lastIndex;
    if (currentIndex >= 0) {
      _lastMainSectionIndex = currentIndex;
    }
    return CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration: reduceMotion ? Duration.zero : TFMotion.emphasized,
      reverseTransitionDuration: reduceMotion
          ? Duration.zero
          : TFMotion.emphasized,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (reduceMotion) return child;
        // 分栏
        // 详情右侧栏位的纵向淡入
        // 单栏整页横向推入
        final isWide = WideScreenHelper.isExpanded(context);
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeOutCubic,
        );
        final offset = isWide
            ? Offset(0, isForward ? 0.06 : -0.06)
            : Offset(isForward ? 0.08 : -0.08, 0);
        final content = FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: offset,
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
        // 背景图模式下不铺实色底
        if (Theme.of(context).scaffoldBackgroundColor == Colors.transparent) {
          return content;
        }
        return ColoredBox(
          color: Theme.of(context).colorScheme.surface,
          child: content,
        );
      },
    );
  }

  /// 聊天占位
  static Widget _chatPlaceholder(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: Text(
          AppLocalizations.of(context)!.chatSelectPlaceholder,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  static Page<void> _chatIndexPage(BuildContext context, GoRouterState state) {
    // 与 ChatShellScreen 的分栏判断一致。
    final isWide = WideScreenHelper.isExpanded(context);
    final Widget page = isWide
        ? _chatPlaceholder(context)
        : const ChatListScreen(
            isAside: false,
            isCollapsed: false,
            isHovering: false,
          );
    return NoTransitionPage<void>(key: state.pageKey, child: page);
  }

  /// 论坛区占位页（宽屏右侧未选论坛时显示）
  static Widget _forumPlaceholder(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: Text(
          AppLocalizations.of(context)!.forumSelectPlaceholder,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  /// 论坛区索引页（URL 为 `/forum`）
  static Page<void> _forumIndexPage(BuildContext context, GoRouterState state) {
    final Widget page = WideScreenHelper.forumKeepsListPane(context)
        ? _forumPlaceholder(context)
        : const ForumScreen(isAside: false);
    return NoTransitionPage<void>(key: state.pageKey, child: page);
  }

  @visibleForTesting
  static String? authRedirect({
    required String path,
    required bool isLoggedIn,
    required bool isRestoringSavedSession,
  }) {
    if (isLoggedIn || isRestoringSavedSession || _publicPaths.contains(path)) {
      return null;
    }
    return login;
  }

  /// 会话恢复
  @visibleForTesting
  static ({String? redirect, String? pendingLocation}) resolveRestoreGate({
    required String path,
    required String location,
    required bool isAwaitingRestore,
    required bool isLoggedIn,
    String? pendingLocation,
  }) {
    if (path == restoringSession) {
      if (isAwaitingRestore) {
        return (redirect: null, pendingLocation: pendingLocation);
      }
      return (
        redirect: pendingLocation ?? (isLoggedIn ? main : login),
        pendingLocation: null,
      );
    }
    if (isAwaitingRestore && !_publicPaths.contains(path)) {
      return (redirect: restoringSession, pendingLocation: location);
    }
    return (redirect: null, pendingLocation: pendingLocation);
  }

  static bool isGuestOnlyPath(String path) => path == login || path == welcome;

  @visibleForTesting
  static bool isValidRegisterStep2Extra(Object? extra) {
    return extra is Map<String, dynamic> &&
        extra['username'] is String &&
        extra['password'] is String &&
        (extra['requiresEmail'] == null || extra['requiresEmail'] is bool) &&
        (extra['captchaStamp'] == null || extra['captchaStamp'] is String) &&
        (extra['captchaCode'] == null || extra['captchaCode'] is String) &&
        (extra['captchaToken'] == null || extra['captchaToken'] is String);
  }

  @visibleForTesting
  static bool isValidRegisterStep3Extra(Object? extra) {
    return extra is Map<String, dynamic> &&
        extra['username'] is String &&
        extra['uid'] is int;
  }

  @visibleForTesting
  static List<RouteBase> forumSectionRoutes() => [
    ShellRoute(
      navigatorKey: forumShellNavigatorKey,
      builder: (context, state, child) {
        return ForumSectionShell(location: state.uri.path, child: child);
      },
      routes: [
        GoRoute(
          path: forum,
          pageBuilder: (context, state) => _forumIndexPage(context, state),
          routes: [
            GoRoute(
              path: 'search',
              builder: (context, state) => const ForumSearchScreen(),
            ),
            GoRoute(
              path: ':forumId',
              builder: (context, state) {
                final forumId = state.pathParameters['forumId']!;
                return ForumDetailScreen(
                  key: ValueKey('forum-$forumId'),
                  forumId: forumId,
                );
              },
              routes: [
                GoRoute(
                  path: 'post/:postId',
                  builder: (context, state) {
                    final forumId = state.pathParameters['forumId']!;
                    final postId = state.pathParameters['postId']!;
                    return ForumPostDetailScreen(
                      key: ValueKey('post-$forumId-$postId'),
                      forumId: forumId,
                      postId: postId,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ];

  static GoRouter createRouter({
    required bool isFirstLaunch,
    required bool hasSavedSession,
  }) {
    String? pendingRestoreLocation;
    final router = GoRouter(
      initialLocation: isFirstLaunch
          ? welcome
          : (hasSavedSession ? main : login),
      refreshListenable: AuthState.instance.sessionListenable,
      // 播放器在被新页面覆盖时暂停
      observers: [appRouteObserver],
      redirect: (context, state) {
        final path = state.uri.path;
        final flags = FeatureFlags.instance;
        final auth = AuthState.instance;

        String? decide() {
          if (path.startsWith(forum) && !flags.forum) return main;
          if (path.startsWith(announcement) && !flags.announcement) {
            return main;
          }
          if (path.startsWith('$chat/U') && !flags.privateChat) return main;
          if (path.startsWith('$chat/G') && !flags.groupChat) return main;
          // 桌面通话浮动面板
          if (useFloatingCallPanel && path.startsWith('$call/')) return main;
          final gate = resolveRestoreGate(
            path: path,
            location: state.uri.toString(),
            isAwaitingRestore: auth.isAwaitingSavedSession,
            isLoggedIn: auth.isLoggedIn,
            pendingLocation: pendingRestoreLocation,
          );
          pendingRestoreLocation = gate.pendingLocation;
          if (gate.redirect != null) return gate.redirect;
          final restoringSavedSession =
              auth.hasStoredCredentials && !auth.isLoggedIn;
          return authRedirect(
            path: path,
            isLoggedIn: auth.isLoggedIn,
            isRestoringSavedSession: restoringSavedSession,
          );
        }

        final redirect = decide();
        if (redirect != null && kDebugMode) {
          talker.warning(
            'router redirect: ${state.uri} -> $redirect '
            '(loggedIn=${auth.isLoggedIn}, awaitingRestore=${auth.isAwaitingSavedSession}, '
            'flags: private=${flags.privateChat} group=${flags.groupChat} '
            'forum=${flags.forum} announcement=${flags.announcement})',
          );
        }
        return redirect;
      },
      routes: [
        ShellRoute(
          builder: (context, state, child) {
            return LockGate(child: child);
          },
          routes: [
            GoRoute(
              path: welcome,
              builder: (context, state) => const WelcomeScreen(),
            ),
            GoRoute(
              path: login,
              builder: (context, state) => const LoginScreen(),
            ),
            GoRoute(
              path: restoringSession,
              builder: (context, state) => const SessionRestoreGateScreen(),
            ),
            GoRoute(
              path: permissionOnboarding,
              builder: (context, state) => const PermissionOnboardingScreen(),
            ),
            GoRoute(
              path: batteryPermission,
              builder: (context, state) => const BatteryOptimizationScreen(),
            ),
            GoRoute(
              path: updateSetup,
              builder: (context, state) => const UpdateSetupScreen(),
            ),
            GoRoute(
              path: settings,
              builder: (context, state) => const SettingsScreen(),
            ),
            GoRoute(
              path: tickets,
              builder: (context, state) => const TicketsScreen(),
            ),
            GoRoute(
              path: register,
              builder: (context, state) {
                final args = state.extra;
                final username = args is Map ? args['username'] : null;
                final password = args is Map ? args['password'] : null;
                return RegisterScreen(
                  initialUsername: username is String ? username : null,
                  initialPassword: password is String ? password : null,
                );
              },
            ),
            GoRoute(
              path: registerStep2,
              redirect: (context, state) =>
                  isValidRegisterStep2Extra(state.extra) ? null : register,
              builder: (context, state) {
                final args = state.extra as Map<String, dynamic>;
                return RegisterStep2Screen(
                  username: args['username'] as String,
                  password: args['password'] as String,
                  requiresEmail: args['requiresEmail'] as bool? ?? false,
                  captchaStamp: args['captchaStamp'] as String?,
                  captchaCode: args['captchaCode'] as String?,
                  captchaToken: args['captchaToken'] as String?,
                );
              },
            ),
            GoRoute(
              path: registerStep3,
              redirect: (context, state) =>
                  isValidRegisterStep3Extra(state.extra) ? null : register,
              builder: (context, state) {
                final args = state.extra as Map<String, dynamic>;
                return RegisterStep3Screen(
                  username: args['username'] as String,
                  uid: args['uid'] as int,
                );
              },
            ),
            GoRoute(
              path: registerSuccess,
              builder: (context, state) => const RegisterSuccessScreen(),
            ),
            GoRoute(
              path: forgotPassword,
              builder: (context, state) => const ForgotPasswordScreen(),
            ),
            GoRoute(
              path: changePassword,
              builder: (context, state) => const ChangePasswordScreen(),
            ),
            GoRoute(
              path: '/user/:userId',
              builder: (context, state) {
                final userId = state.pathParameters['userId']!;
                return UserProfileScreen(userId: userId);
              },
            ),
            GoRoute(
              path: about,
              builder: (context, state) => const AboutScreen(),
            ),
            GoRoute(
              path: browser,
              builder: (context, state) {
                final extra = state.extra;
                return BrowserScreen(
                  initialUrl: extra is String ? extra : null,
                );
              },
            ),
            GoRoute(
              path: browserHistory,
              builder: (context, state) =>
                  const BrowserListScreen(mode: BrowserListMode.history),
            ),
            GoRoute(
              path: browserBookmarks,
              builder: (context, state) =>
                  const BrowserListScreen(mode: BrowserListMode.bookmarks),
            ),
            GoRoute(
              path: licenses,
              builder: (context, state) => const LicensesScreen(),
            ),
            GoRoute(
              path: '/call/:peerUid',
              builder: (context, state) {
                final peerUid = int.tryParse(
                  state.pathParameters['peerUid'] ?? '',
                );
                if (peerUid == null) {
                  return Scaffold(
                    body: Center(
                      child: Text(
                        AppLocalizations.of(context)!.callInvalidRequest,
                      ),
                    ),
                  );
                }
                return CallScreen(peerUid: peerUid);
              },
            ),
            GoRoute(
              path: profileEdit,
              builder: (context, state) => const ProfileEditScreen(),
            ),
            GoRoute(
              path: friendRequests,
              builder: (context, state) => const FriendRequestsScreen(),
            ),
            GoRoute(
              path: sessionDevices,
              builder: (context, state) {
                final args = state.extra;
                final uid = args is Map ? args['uid'] : null;
                final username = args is Map ? args['username'] : null;
                return SessionDevicesScreen(
                  targetUid: uid is int ? uid : null,
                  targetUsername: username is String ? username : null,
                );
              },
            ),
            GoRoute(
              path: groupSearch,
              builder: (context, state) => const GroupSearchScreen(),
            ),
            GoRoute(
              path: universalSearch,
              builder: (context, state) => const UniversalSearchScreen(),
            ),
            GoRoute(
              path: forward,
              builder: (context, state) {
                final args = state.extra;
                final message = args is ChatMessage ? args : null;
                if (message == null) {
                  // 缺少转发目标消息时直接回退，避免强解包崩溃
                  return Scaffold(
                    body: Center(
                      child: Text(AppLocalizations.of(context)!.forwardFailed),
                    ),
                  );
                }
                return ForwardScreen(message: message);
              },
            ),
            GoRoute(
              path: groupProfile,
              builder: (context, state) {
                final gid = state.pathParameters['gid']!;
                final args = state.extra;
                final Map<String, dynamic>? initialData = args is Map
                    ? args['initialData'] as Map<String, dynamic>?
                    : null;
                final String? groupName = args is Map
                    ? args['groupName'] as String?
                    : null;
                return GroupProfileScreen(
                  gid: gid,
                  initialData: initialData,
                  initialGroupName: groupName,
                );
              },
            ),
            StatefulShellRoute.indexedStack(
              builder: (context, state, navigationShell) {
                return MainScreen(
                  child: navigationShell,
                  onBranchSelected: (branchIndex) {
                    // 收起二级页面/二级界面
                    dismissSectionOverlays();
                    navigationShell.goBranch(
                      branchIndex,
                      // 始终回到分支首屏，避免返回时仍停留在上次的子页面
                      initialLocation: true,
                    );
                  },
                );
              },
              // 分支顺序固定 chat / announcement / forum / account / admin
              branches: [
                // 聊天常驻
                // 跨切换保持不重建
                StatefulShellBranch(
                  navigatorKey: chatBranchNavigatorKey,
                  routes: [
                    ShellRoute(
                      navigatorKey: chatShellNavigatorKey,
                      builder: (context, state, child) {
                        return ChatShellScreen(child: child);
                      },
                      routes: [
                        // CHAT NB!
                        GoRoute(path: main, redirect: (context, state) => chat),
                        GoRoute(
                          path: chat,
                          pageBuilder: (context, state) =>
                              _chatIndexPage(context, state),
                          routes: [
                            GoRoute(
                              path: ':roomId',
                              pageBuilder: (context, state) {
                                final roomId = state.pathParameters['roomId']!;
                                final reduceMotion =
                                    MediaQuery.disableAnimationsOf(context);
                                final detail = ChatDetailScreen(
                                  key: ValueKey(roomId),
                                  roomId: roomId,
                                  initialMessageMid: int.tryParse(
                                    state.uri.queryParameters['mid'] ?? '',
                                  ),
                                  initialMessageId:
                                      state.uri.queryParameters['messageId'],
                                  initialMessageClientMid:
                                      state.uri.queryParameters['clientMid'],
                                );
                                if (reduceMotion) {
                                  return NoTransitionPage<void>(
                                    key: state.pageKey,
                                    child: detail,
                                  );
                                }
                                // 自定义转场使用 opaque 路由
                                // 转场结束后下层索引页不再绘制
                                if (!WideScreenHelper.isExpanded(context)) {
                                  // 单栏（窄屏或 medium）：整屏从右滑入
                                  return CustomTransitionPage<void>(
                                    key: state.pageKey,
                                    opaque: true,
                                    transitionDuration: const Duration(
                                      milliseconds: 300,
                                    ),
                                    reverseTransitionDuration: const Duration(
                                      milliseconds: 260,
                                    ),
                                    child: detail,
                                    transitionsBuilder:
                                        (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                          child,
                                        ) {
                                          final curved = CurvedAnimation(
                                            parent: animation,
                                            curve: Curves.easeOutCubic,
                                            reverseCurve: Curves.easeInCubic,
                                          );
                                          return SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(1, 0),
                                              end: Offset.zero,
                                            ).animate(curved),
                                            child: child,
                                          );
                                        },
                                  );
                                }
                                // 宽屏
                                return CustomTransitionPage<void>(
                                  key: state.pageKey,
                                  opaque: true,
                                  transitionDuration: const Duration(
                                    milliseconds: 260,
                                  ),
                                  reverseTransitionDuration: const Duration(
                                    milliseconds: 240,
                                  ),
                                  child: detail,
                                  transitionsBuilder:
                                      (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                        child,
                                      ) {
                                        final curved = CurvedAnimation(
                                          parent: animation,
                                          curve: Curves.easeOutCubic,
                                          reverseCurve: Curves.easeInCubic,
                                        );
                                        return FadeTransition(
                                          opacity: curved,
                                          child: SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(0.05, 0),
                                              end: Offset.zero,
                                            ).animate(curved),
                                            child: child,
                                          ),
                                        );
                                      },
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                // 公告
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: announcement,
                      pageBuilder: (context, state) => _mainSectionPage(
                        context,
                        state,
                        const AnnouncementScreen(),
                      ),
                    ),
                  ],
                ),
                // 论坛
                StatefulShellBranch(
                  navigatorKey: forumBranchNavigatorKey,
                  routes: forumSectionRoutes(),
                ),
                // 账户
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: account,
                      pageBuilder: (context, state) => _mainSectionPage(
                        context,
                        state,
                        const AccountScreen(),
                      ),
                    ),
                    GoRoute(
                      path: notifications,
                      builder: (context, state) => const NotificationsScreen(),
                    ),
                    GoRoute(
                      path: stickerMarket,
                      builder: (context, state) =>
                          const StickerMarketplaceScreen(),
                    ),
                    GoRoute(
                      path: myStickers,
                      builder: (context, state) => const MyStickerPacksScreen(),
                    ),
                  ],
                ),
                // 管理
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: admin,
                      redirect: (context, state) {
                        return AuthState.instance.currentUser?.hasAdminAccess ==
                                true
                            ? null
                            : AppRoutes.account;
                      },
                      pageBuilder: (context, state) =>
                          _mainSectionPage(context, state, const AdminScreen()),
                    ),
                    GoRoute(
                      path: adminTickets,
                      redirect: (context, state) {
                        return AuthState.instance.currentUser?.hasAdminAccess ==
                                true
                            ? null
                            : AppRoutes.account;
                      },
                      pageBuilder: (context, state) => _mainSectionPage(
                        context,
                        state,
                        const TicketsScreen(adminMode: true),
                      ),
                    ),
                    GoRoute(
                      path: adminPendingForums,
                      redirect: (context, state) {
                        return AuthState.instance.currentUser?.hasAdminAccess ==
                                true
                            ? null
                            : AppRoutes.account;
                      },
                      pageBuilder: (context, state) => _mainSectionPage(
                        context,
                        state,
                        const PendingForumsScreen(),
                      ),
                    ),
                    GoRoute(
                      path: adminDefaultAssets,
                      redirect: (context, state) {
                        return AuthState.instance.currentUser?.hasAdminAccess ==
                                true
                            ? null
                            : AppRoutes.account;
                      },
                      pageBuilder: (context, state) => _mainSectionPage(
                        context,
                        state,
                        const DefaultAssetsScreen(),
                      ),
                    ),
                    GoRoute(
                      path: adminServerSettings,
                      redirect: (context, state) {
                        return AuthState.instance.currentUser?.isRoot == true
                            ? null
                            : AppRoutes.admin;
                      },
                      pageBuilder: (context, state) => _mainSectionPage(
                        context,
                        state,
                        const ServerSettingsScreen(),
                      ),
                    ),
                    GoRoute(
                      path: adminAccountManagement,
                      redirect: (context, state) {
                        return AuthState.instance.currentUser?.hasAdminAccess ==
                                true
                            ? null
                            : AppRoutes.account;
                      },
                      pageBuilder: (context, state) => _mainSectionPage(
                        context,
                        state,
                        const AccountManagementScreen(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );

    String? previousUri;
    router.routerDelegate.addListener(() {
      final uri = router.routerDelegate.currentConfiguration.uri.toString();
      if (uri != previousUri) {
        talker.debug('Route: $previousUri -> $uri');
        previousUri = uri;
      }
    });

    return router;
  }
}
