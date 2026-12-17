import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/l10n/app_localizations.dart';
import 'package:touchfish_client/models/notification_model.dart';
import 'package:touchfish_client/screens/notifications_screen.dart';
import 'package:touchfish_client/services/notification_service.dart';

Widget _buildApp() {
  final router = GoRouter(
    initialLocation: '/notifications',
    routes: [
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(path: '/account', builder: (_, _) => const Scaffold(body: SizedBox())),
    ],
  );
  return MaterialApp.router(
    routerConfig: router,
    locale: const Locale('zh'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
  );
}

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(Tab, label));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('ok render empty state notification', (tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(find.byTooltip('返回'), findsOneWidget);
    expect(
      find.text('公告、处罚、好友申请等系统通知都会出现在这里'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('first screen shows priority notifications only', (tester) async {
    NotificationService.instance.debugReplaceNotifications([
      NotificationInfo(
        id: 1,
        timeStamp: 1,
        event: 'punishment.created',
        title: '你收到一条警告',
        content: '理由：刷屏',
        meta: const {'punishment_id': 1},
      ),
      NotificationInfo(
        id: 2,
        timeStamp: 2,
        event: 'forum.post.deleted',
        title: '帖子已删除',
        content: '内容',
      ),
      NotificationInfo(
        id: 3,
        timeStamp: 3,
        event: 'custom.thing',
        title: '自定义事件',
        content: '任意类型也要能显示',
      ),
    ]);

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull, reason: '构建期不应有异常');
    // 默认落在「重点」：可执行/重要事件可见，未知事件不在第一屏
    expect(find.text('你收到一条警告'), findsOneWidget);
    expect(find.text('帖子已删除'), findsOneWidget);
    expect(find.text('自定义事件'), findsNothing);
    expect(find.text('共 2 条 · 未读 2 条'), findsOneWidget);

    await _tapTab(tester, '全部');
    expect(find.text('你收到一条警告'), findsOneWidget);
    expect(find.text('帖子已删除'), findsOneWidget);
    expect(find.text('自定义事件'), findsOneWidget);
    expect(find.text('共 3 条 · 未读 3 条'), findsOneWidget);
    // 未知事件归入系统，不再出现游离的「其它」分类
    expect(find.text('其它'), findsNothing);

    await _tapTab(tester, '系统');
    expect(find.text('你收到一条警告'), findsOneWidget);
    expect(find.text('自定义事件'), findsOneWidget);
    expect(find.text('帖子已删除'), findsNothing);

    await _tapTab(tester, '论坛');
    expect(find.text('帖子已删除'), findsOneWidget);
    expect(find.text('你收到一条警告'), findsNothing);

    NotificationService.instance.debugReplaceNotifications(const []);
  });

  testWidgets('ticket and session notifications have proper categories', (
    tester,
  ) async {
    NotificationService.instance.debugReplaceNotifications([
      NotificationInfo(
        id: 51,
        timeStamp: 5,
        event: 'ticket.replied',
        title: '工单有新回复',
        content: '客服回复了你的工单',
      ),
      NotificationInfo(
        id: 52,
        timeStamp: 4,
        event: 'ticket.created',
        title: '工单已提交',
        content: '你的工单已提交',
      ),
      NotificationInfo(
        id: 53,
        timeStamp: 3,
        event: 'session_replaced',
        title: '会话已被替换',
        content: '达到登录设备上限',
      ),
      NotificationInfo(
        id: 54,
        timeStamp: 2,
        event: 'announcement.created',
        title: '收到新公告',
        content: '公告内容',
      ),
      NotificationInfo(
        id: 55,
        timeStamp: 1,
        event: 'friend.request',
        title: '新的好友申请',
        content: '请求添加你为好友',
      ),
    ]);

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    // 重点：工单回复、会话被替换、好友申请
    expect(find.text('工单有新回复'), findsOneWidget);
    expect(find.text('会话已被替换'), findsOneWidget);
    expect(find.text('新的好友申请'), findsOneWidget);
    expect(find.text('工单已提交'), findsNothing);
    expect(find.text('收到新公告'), findsNothing);
    expect(find.text('另有 2 条普通通知'), findsOneWidget);

    await _tapTab(tester, '全部');
    expect(find.text('收到新公告'), findsOneWidget);
    expect(find.text('工单已提交'), findsOneWidget);
    expect(find.text('其它'), findsNothing);

    await _tapTab(tester, '工单');
    expect(find.text('工单有新回复'), findsOneWidget);
    expect(find.text('工单已提交'), findsOneWidget);
    expect(find.text('新的好友申请'), findsNothing);

    await _tapTab(tester, '系统');
    expect(find.text('会话已被替换'), findsOneWidget);
    expect(find.text('工单有新回复'), findsNothing);

    NotificationService.instance.debugReplaceNotifications(const []);
  });

  testWidgets('read notifications still appear in the list', (tester) async {
    NotificationService.instance.debugReplaceNotifications([
      NotificationInfo(
        id: 11,
        timeStamp: 5,
        readAt: 5,
        event: 'punishment.created',
        title: '你收到一条警告',
        content: '理由：刷屏',
        meta: const {'punishment_id': 1},
      ),
      NotificationInfo(
        id: 12,
        timeStamp: 6,
        event: 'announcement.created',
        title: '公告标题',
        content: '公告内容',
      ),
    ]);

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(find.text('你收到一条警告'), findsOneWidget);
    expect(find.text('公告标题'), findsNothing);

    await _tapTab(tester, '全部');
    expect(find.text('你收到一条警告'), findsOneWidget);
    expect(find.text('公告标题'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('notification-unread-12')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('notification-unread-11')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);

    NotificationService.instance.debugReplaceNotifications(const []);
  });

  testWidgets('group events show under the group filter 😭我是大区', (tester) async {
    NotificationService.instance.debugReplaceNotifications([
      NotificationInfo(
        id: 31,
        timeStamp: 3,
        event: 'group.admin.added',
        title: '你已成为群管理员',
        content: '群主把你设为了管理员',
        meta: const {'gid': 9},
      ),
      NotificationInfo(
        id: 32,
        timeStamp: 2,
        event: 'group.left',
        title: '已退出群聊',
        content: '你已退出群聊。',
        meta: const {'gid': 9},
      ),
      NotificationInfo(
        id: 33,
        timeStamp: 1,
        event: 'punishment.created',
        title: '警告',
        content: '理由：刷屏',
      ),
    ]);

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(find.text('你已成为群管理员'), findsOneWidget);
    expect(find.text('警告'), findsOneWidget);
    expect(find.text('已退出群聊'), findsNothing);

    await _tapTab(tester, '系统');
    expect(find.text('你已成为群管理员'), findsNothing);
    expect(find.text('警告'), findsOneWidget);

    await _tapTab(tester, '群组');
    expect(find.text('你已成为群管理员'), findsOneWidget);
    expect(find.text('已退出群聊'), findsOneWidget);
    expect(find.text('警告'), findsNothing);

    NotificationService.instance.debugReplaceNotifications(const []);
  });

  testWidgets('mark all read shows when only server unread remains', (
    tester,
  ) async {
    NotificationService.instance.debugReplaceNotifications([
      NotificationInfo(
        id: 41,
        timeStamp: 4,
        readAt: 4,
        event: 'announcement.created',
        title: '公告标题',
        content: '公告内容',
      ),
    ], unreadCount: 3);

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    // 默认「重点」为空，先切到全部才能看到服务端剩余未读
    await _tapTab(tester, '全部');
    expect(find.widgetWithText(TextButton, '全部已读'), findsOneWidget);

    await _tapTab(tester, '系统');
    expect(find.widgetWithText(TextButton, '全部已读'), findsNothing);

    NotificationService.instance.debugReplaceNotifications(
      const [],
      unreadCount: 0,
    );
  });

  testWidgets('nomore please notification', (tester) async {
    NotificationService.instance.debugReplaceNotifications([
      NotificationInfo(
        id: 21,
        timeStamp: 7,
        event: 'announcement.created',
        title: '公告标题',
        content: '公告内容',
      ),
    ]);
    NotificationService.instance.debugSetHasMore(false);

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    await _tapTab(tester, '全部');
    expect(find.text('没有更多通知了'), findsOneWidget);

    NotificationService.instance.debugReplaceNotifications(const []);
    NotificationService.instance.debugSetHasMore(true);
  });
}
