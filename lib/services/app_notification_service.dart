import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:window_manager/window_manager.dart';
import 'package:http/http.dart' as http;

import '../models/app_notification.dart';
import '../models/notification_level.dart';
import '../models/settings_service.dart';
import '../l10n/app_localizations.dart';
import '../utils/l10n.dart';
import '../utils/notification_avatar_attachment.dart';
import '../utils/talker.dart';
import 'api/rest_http_logger.dart';
import 'inline_reply_service.dart';
import 'permission_center.dart';
import 'sound_service.dart';

const appNotificationBaseDuration = Duration(seconds: 5);

List<AndroidNotificationAction> buildInlineReplyActions(
  AppLocalizations l10n,
) {
  return [
    AndroidNotificationAction(
      'reply',
      l10n.notificationReplyAction,
      inputs: [AndroidNotificationActionInput(label: l10n.notificationReplyInputHint)],
      allowGeneratedReplies: true,
      cancelNotification: false,
      semanticAction: SemanticAction.reply,
    ),
  ];
}

@pragma('vm:entry-point')
void onNotificationActionBackground(NotificationResponse response) {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(InlineReplyService.handle(response));
}

class AppNotificationItem {
  final AppNotification notification;
  final int index;
  final Duration duration;
  final bool dismissed;

  const AppNotificationItem({
    required this.notification,
    required this.index,
    required this.duration,
    this.dismissed = false,
  });

  AppNotificationItem copyWith({bool? dismissed}) => AppNotificationItem(
    notification: notification,
    index: index,
    duration: duration,
    dismissed: dismissed ?? this.dismissed,
  );
}

/// 通知分级状态。
///
/// 用于在应用内维护每个联系人的最新一条待展示消息，
/// 以及联系人总数与消息总数（一级通知/二级通知需要）。
class NotificationLevelState {
  /// senderKey -> 最近一条消息通知
  final Map<String, AppNotification> latestBySender = {};

  /// senderKey -> 消息条数（重复消息不计）
  final Map<String, int> countBySender = {};

  /// senderKey -> 最近一次写入
  final Map<String, DateTime> _enteredAt = {};

  /// senderKey -> 到达序号（单调递增）
  final Map<String, int> _arrivalSeq = {};
  int _nextSeq = 0;

  /// 有未读消息的联系人数
  int get senderCount => latestBySender.length;

  /// 消息总条数
  int get messageCount =>
      countBySender.values.fold(0, (sum, count) => sum + count);

  /// 真正最近到达的一条通知
  ///
  /// 不能用 entries.last
  AppNotification? get newest {
    if (latestBySender.isEmpty) return null;
    String? newestKey;
    var newestSeq = -1;
    for (final key in latestBySender.keys) {
      final seq = _arrivalSeq[key] ?? 0;
      if (seq > newestSeq) {
        newestSeq = seq;
        newestKey = key;
      }
    }
    return newestKey == null ? null : latestBySender[newestKey];
  }

  void add(AppNotification notification, {DateTime? now}) {
    final senderKey = notification.senderKey;
    if (senderKey == null || senderKey.isEmpty) return;
    countBySender[senderKey] = (countBySender[senderKey] ?? 0) + 1;
    latestBySender[senderKey] = notification;
    _enteredAt[senderKey] = now ?? DateTime.now();
    _arrivalSeq[senderKey] = ++_nextSeq;
  }

  /// 摘除某个会话
  void removeSender(String senderKey) {
    latestBySender.remove(senderKey);
    countBySender.remove(senderKey);
    _enteredAt.remove(senderKey);
    _arrivalSeq.remove(senderKey);
  }

  /// 淘汰超时条目
  void prune(Duration ttl, {DateTime? now}) {
    if (_enteredAt.isEmpty) return;
    final cutoff = (now ?? DateTime.now()).subtract(ttl);
    final expired = _enteredAt.entries
        .where((entry) => entry.value.isBefore(cutoff))
        .map((entry) => entry.key)
        .toList(growable: false);
    for (final senderKey in expired) {
      removeSender(senderKey);
    }
  }

  void clear() {
    latestBySender.clear();
    countBySender.clear();
    _enteredAt.clear();
    _arrivalSeq.clear();
  }
}

class AppNotificationService extends ChangeNotifier
    with WidgetsBindingObserver {
  static final AppNotificationService instance = AppNotificationService._();
  AppNotificationService._();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final Map<String, Timer> _timers = {};
  final List<AppNotificationItem> _items = [];
  final NotificationLevelState _levelState = NotificationLevelState();
  GoRouter? _router;
  AppLifecycleState _lifecycleState = AppLifecycleState.resumed;
  bool _initialized = false;
  bool _observersRegistered = false;
  bool _localNotificationsReady = false;
  bool _permissionRequested = false;
  bool _suppressInAppBanners = false;
  Timer? _bannerSuppressionTimer;

  static const Duration _levelStateTtl = Duration(seconds: 30);

  /// 仅测试用
  @visibleForTesting
  NotificationLevel? debugNotificationLevel;

  List<AppNotificationItem> get items => List.unmodifiable(_items);

  @visibleForTesting
  void attachRouterForTesting(GoRouter? router) {
    _router = router;
  }

  /// xsfx，we need you!
  NotificationVisibility get _lockscreenVisibility =>
      SettingsService.instance.getValue<bool>('lockscreenReply', true)
          ? NotificationVisibility.public
          : NotificationVisibility.private;

  /// 当前生效的通知分级。
  ///
  /// 分级只影响横幅展示逻辑，通知中心数据不变。
  /// 仅 Android 支持分级；其他平台始终为 [NotificationLevel.full]（原行为）。
  /// Only A(ndroid) can do!
  NotificationLevel get notificationLevel {
    final override = debugNotificationLevel;
    if (override != null) return override;
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        Platform.isAndroid) {
      return NotificationLevel.fromSetting(
        SettingsService.instance.getValue<String>('notificationLevel', '2'),
      );
    }
    return NotificationLevel.full;
  }

  /// 当前是否仅在收集聊天通知
  bool _isChatNotification(AppNotification notification) =>
      notification.topic == 'message.private' ||
      notification.topic == 'message.group';

  
  /// 不爆炸死 wyf
  void suppressInAppBanners(Duration duration) {
    _suppressInAppBanners = true;
    _bannerSuppressionTimer?.cancel();
    _bannerSuppressionTimer = Timer(duration, () {
      _suppressInAppBanners = false;
    });
  }

  Future<void> initialize(GoRouter router) async {
    _router = router;
    // 冷启动时可本来处于后台
    _lifecycleState =
        WidgetsBinding.instance.lifecycleState ?? _lifecycleState;
    if (_initialized) return;
    _initialized = true;
    if (!_observersRegistered) {
      _observersRegistered = true;
      WidgetsBinding.instance.addObserver(this);
      SettingsService.instance.addListener(_onSettingsChanged);
    }
    if (kIsWeb) return;

    final l10n = currentAppLocalizations();
    final darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    final settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: darwinSettings,
      macOS: darwinSettings,
      linux: LinuxInitializationSettings(
        defaultActionName: l10n.notificationOpenAction,
      ),
      windows: WindowsInitializationSettings(
        appName: 'TouchFish',
        appUserModelId: 'TouchFish.Client',
        guid: '9784cc11-fda8-4a30-9e8f-d3da56d097cc',
      ),
    );
    try {
      await _localNotifications.initialize(
        settings,
        onDidReceiveNotificationResponse: _onNotificationResponse,
        onDidReceiveBackgroundNotificationResponse:
            onNotificationActionBackground,
      );
      _localNotificationsReady = true;
      await _requestPermissionIfEnabled();
      final launchDetails = await _localNotifications
          .getNotificationAppLaunchDetails();
      final payload = launchDetails?.notificationResponse?.payload;
      if (launchDetails?.didNotificationLaunchApp == true && payload != null) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => openRoute(
            AppNotification.parsePayload(payload).route,
            replace: true,
          ),
        );
      }
    } catch (error, stackTrace) {
      talker.error(
        'Local notification initialization failed',
        error,
        stackTrace,
      );
      // 初始化失败时重置标志，允许后续通过设置变更等时机重试。
      // 例如 release 构建中 smallIcon 资源被资源收缩器移除时，
      // 初始化会抛出 invalid_icon 异常，若不重置则通知功能永久失效。
      _initialized = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final previous = _lifecycleState;
    _lifecycleState = state;
    // 切入后台
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _resetBanners();
    } else if (state == AppLifecycleState.resumed &&
        (previous == AppLifecycleState.paused ||
            previous == AppLifecycleState.hidden)) {
      _resetBanners();
    }
  }

  /// 清空应用内横幅与聚合状态
  void _resetBanners() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _items.clear();
    _levelState.clear();
    notifyListeners();
  }

  @visibleForTesting
  void debugSetLifecycle(AppLifecycleState state) =>
      didChangeAppLifecycleState(state);

  Future<void> present(AppNotification notification) async {
    final settings = SettingsService.instance;
    if (!_isNotificationTypeEnabled(notification)) return;

    final level = notificationLevel;
    final isChat = _isChatNotification(notification);
    final isAggregating = isChat && level != NotificationLevel.full;

    // 非三级/非聊天通知：始终以完整方式走原逻辑
    if (!isAggregating) {
      await _presentOne(notification);
      return;
    }

    // 三级以外的前台/后台：聊天通知按分级聚合展示
    if (await _shouldShowInApp()) {
      if (_suppressInAppBanners) return;
      if (!settings.getValue<bool>('inAppNotifications', true)) return;
      _levelState.add(notification);
      _playNotificationFeedback(notification: notification);
      _rebuildAggregatedBanners();
      return;
    }

    if (!settings.getValue<bool>('systemNotifications', true)) return;
    _levelState.add(notification);
    await _showAggregatedSystemNotification();
  }

  /// 强提醒
  /// 绕过登录时的横幅抑制
  Future<void> presentUrgent(AppNotification notification) async {
    if (!canShowInApp(notification)) return;
    if (!await _shouldShowInApp()) {
      if (kIsWeb) return;
      if (!SettingsService.instance.getValue<bool>('systemNotifications', true)) {
        return;
      }
      await _showSystemNotification(notification);
      return;
    }
    // 强提醒用更尖锐的 alert
    _playNotificationFeedback(sound: AppSound.alert);
    add(notification);
  }

  /// 来电提示
  Future<String?> presentIncomingCall({
    required String title,
    required String body,
    required String route,
    required String id,
    String? subtitle,
    String? avatarUrl,
  }) async {
    if (kIsWeb) return null;
    final settings = SettingsService.instance;
    if (!settings.getValue<bool>('systemNotifications', true) ||
        !_localNotificationsReady) {
      // 用户关了系统通知
      _hapticOnly();
      add(
        AppNotification(
          id: id,
          title: title,
          body: body,
          subtitle: subtitle,
          avatarUrl: avatarUrl,
          route: route,
          topic: 'call.invite',
        ),
      );
      return id;
    }
    await _showSystemNotification(
      AppNotification(
        id: id,
        title: title,
        body: body,
        subtitle: subtitle,
        avatarUrl: avatarUrl,
        route: route,
        topic: 'call.invite',
      ),
    );
    return id;
  }

  /// 收起来电通知
  Future<void> dismissIncomingCall(String? id) async {
    if (id == null || id.isEmpty || kIsWeb) return;
    remove(id);
    if (!_localNotificationsReady) return;
    try {
      await _localNotifications.cancel(_stableId(id));
    } catch (error) {
      talker.debug('Failed to dismiss the incoming call notification: $error');
    }
  }

  Future<void> _presentOne(AppNotification notification) async {
    final settings = SettingsService.instance;
    if (await _shouldShowInApp()) {
      if (_suppressInAppBanners) return;
      if (!settings.getValue<bool>('inAppNotifications', true)) return;
      _playNotificationFeedback(notification: notification);
      add(notification);
      return;
    }

    if (!settings.getValue<bool>('systemNotifications', true)) return;
    await _showSystemNotification(notification);
  }

  /// 播放提示音 + 触感
  void _playNotificationFeedback({
    AppNotification? notification,
    AppSound? sound,
  }) {
    SoundService.instance.play(sound ?? _soundForNotification(notification));
    if (!kIsWeb &&
        SettingsService.instance.getValue<bool>('notifyWithHaptic', true)) {
      unawaited(HapticFeedback.lightImpact());
    }
  }

  AppSound _soundForNotification(AppNotification? notification) {
    if (notification != null && notification.topic.startsWith('message.')) {
      return AppSound.message;
    }
    return AppSound.notification;
  }

  /// 只给触感、不发声（来电的铃声由 CallService 负责）。
  void _hapticOnly() {
    if (kIsWeb) return;
    if (!SettingsService.instance.getValue<bool>('notifyWithHaptic', true)) {
      return;
    }
    unawaited(HapticFeedback.lightImpact());
  }

  /// 根据当前通知分级重建聚合后的应用内横幅列表
  ///
  /// 一级：只保留一条汇总横幅（始终最多一条）
  /// 二级：每个联系人保留一条，显示该联系人的最后一条消息
  void _rebuildAggregatedBanners() {
    final level = notificationLevel;
    _levelState.prune(_levelStateTtl);

    final newItems = <AppNotificationItem>[];

    if (level == NotificationLevel.minimal) {
      if (_levelState.senderCount > 0) {
        final summary = _buildSummaryNotification(
          currentAppLocalizations(),
        );
        newItems.add(
          AppNotificationItem(
            notification: summary,
            index: 0,
            duration: appNotificationBaseDuration,
          ),
        );
      }
    } else {
      final entries = _levelState.latestBySender.entries.toList();
      for (var i = 0; i < entries.length; i++) {
        final notification = entries[i].value;
        newItems.add(
          AppNotificationItem(
            notification: notification,
            index: i,
            duration: appNotificationBaseDuration + Duration(seconds: i),
          ),
        );
      }
    }

    final liveIds = newItems
        .map((item) => item.notification.id)
        .toSet();

    // 只清理已不在列表定时器
    _timers.removeWhere((id, timer) {
      if (liveIds.contains(id)) return false;
      timer.cancel();
      return true;
    });
    for (final item in newItems) {
      final id = item.notification.id;
      if (_timers.containsKey(id)) continue;
      _timers[id] = Timer(item.duration, () => dismiss(id));
    }

    _items
      ..clear()
      ..addAll(newItems);
    notifyListeners();
  }

  AppNotification _buildSummaryNotification(AppLocalizations l10n) {
    final contacts = _levelState.senderCount;
    final messages = _levelState.messageCount;
    return AppNotification(
      id: 'level_summary',
      title: l10n.notificationSummaryTitle,
      body: l10n.notificationLevelSummary(contacts, messages),
      route: '/chat',
      topic: 'message.summary',
      subtitle: l10n.notificationSummarySubtitle,
    );
  }

  /// 聚合模式下的系统通知：将聚合状态直接显示为一条系统通知。
  Future<void> _showAggregatedSystemNotification() async {
    if (_levelState.senderCount == 0) return;
    final l10n = currentAppLocalizations();
    final level = notificationLevel;
    final summary = _buildSummaryNotification(l10n);
    // 取真正最新
    final notification = _levelState.newest;
    if (notification == null) return;

    final body = level == NotificationLevel.minimal
        ? '${summary.body}\n${notification.body}'
        : notification.body;

    final androidDetails = AndroidNotificationDetails(
      'touchfish_notifications',
      l10n.notificationChannelName,
      channelDescription: l10n.notificationChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      playSound: SettingsService.instance.getValue<bool>(
        'notificationSound',
        true,
      ),
      visibility: _lockscreenVisibility,
      actions:
          level == NotificationLevel.perSender && notification.canReply
              ? buildInlineReplyActions(l10n)
              : null,
    );

    final details = NotificationDetails(android: androidDetails);

    try {
      await _localNotifications.show(
        _stableId('level_aggregate'),
        notification.title,
        body,
        details,
        payload: notification.payload,
      );
    } catch (error, stackTrace) {
      talker.error('Failed to show aggregated system notification', error, stackTrace);
    }
  }

  Future<bool> _shouldShowInApp() async {
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.macOS ||
            defaultTargetPlatform == TargetPlatform.linux)) {
      try {
        if (await windowManager.isFocused()) return true;
      } catch (error) {
        talker.warning('Failed to read desktop window focus state: $error');
      }
    }
    return _lifecycleState == AppLifecycleState.resumed;
  }

  bool canShowInApp(AppNotification notification) {
    return SettingsService.instance.getValue<bool>(
          'inAppNotifications',
          true,
        ) &&
        _isNotificationTypeEnabled(notification);
  }

  bool canShowSystem(AppNotification notification) {
    return !kIsWeb &&
        _localNotificationsReady &&
        SettingsService.instance.getValue<bool>('systemNotifications', true) &&
        _isNotificationTypeEnabled(notification);
  }

  void showInAppTest(AppNotification notification) {
    if (!canShowInApp(notification)) return;
    _playNotificationFeedback(notification: notification);
    add(notification);
  }

  Future<bool> showSystemTest(AppNotification notification) async {
    if (!canShowSystem(notification)) return false;
    return _showSystemNotification(notification);
  }

  bool _isNotificationTypeEnabled(AppNotification notification) {
    final settings = SettingsService.instance;
    if (notification.topic == 'message.private') {
      return settings.getValue<bool>('privateChat', true);
    }
    if (notification.topic == 'message.group') {
      return settings.getValue<bool>('groupChat', true);
    }
    if (notification.topic == 'message.summary') return true;
    return true;
  }

  void add(AppNotification notification, {Duration? duration}) {
    if (_items.any((item) => item.notification.id == notification.id)) {
      return;
    }
    final item = AppNotificationItem(
      notification: notification,
      index: _items.length,
      duration:
          duration ??
          appNotificationBaseDuration + Duration(seconds: _items.length),
    );
    _items.add(item);
    _timers[item.notification.id] = Timer(
      item.duration,
      () => dismiss(item.notification.id),
    );
    notifyListeners();
  }

  void dismiss(String id) {
    _timers.remove(id)?.cancel();
    final index = _items.indexWhere((item) => item.notification.id == id);
    if (index < 0 || _items[index].dismissed) return;
    final item = _items[index];
    _items[index] = item.copyWith(dismissed: true);

    final senderKey = item.notification.senderKey;
    if (item.notification.topic == 'message.summary') {
      // 一级汇总横幅消失后重新计数
      _levelState.clear();
    } else if (senderKey != null && senderKey.isNotEmpty) {
      _levelState.removeSender(senderKey);
    }
    Timer(const Duration(milliseconds: 600), () {
      if (_items.any((item) => item.notification.id == id && item.dismissed)) {
        remove(id);
      }
    });
    notifyListeners();
  }

  void remove(String id) {
    _timers.remove(id)?.cancel();
    _items.removeWhere((item) => item.notification.id == id);
    notifyListeners();
  }

  void clear() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _items.clear();
    _levelState.clear();
    notifyListeners();
  }

  void open(AppNotification notification) {
    dismiss(notification.id);
    openRoute(notification.route, replace: true);
  }

  void openRoute(String route, {bool replace = false}) {
    if (!route.startsWith('/')) return;
    final router = _router;
    if (router == null) return;
    if (router.routerDelegate.currentConfiguration.uri.toString() == route) {
      return;
    }
    if (replace) {
      router.go(route);
    } else {
      router.push(route);
    }
  }

  Future<bool> _showSystemNotification(AppNotification notification) async {
    AndroidBitmap<Object>? senderAvatar;
    List<DarwinNotificationAttachment>? darwinAttachments;
    List<WindowsImage> windowsImages = const [];
    LinuxNotificationIcon? linuxIcon;
    if (notification.avatarUrl != null && notification.avatarUrl!.startsWith('http')) {
      final avatarUri = Uri.parse(notification.avatarUrl!);
      logRestRequestDebug(method: 'GET', uri: avatarUri);
      try {
        final response = await http.get(avatarUri).timeout(const Duration(seconds: 3));
        if (response.statusCode >= 200 && response.statusCode < 300 && response.bodyBytes.isNotEmpty) {
          logRestResponseDebug(
            method: 'GET',
            uri: avatarUri,
            statusCode: response.statusCode,
            responseBody: '<${response.bodyBytes.length} bytes>',
          );
          senderAvatar = ByteArrayAndroidBitmap(Uint8List.fromList(response.bodyBytes));
        } else {
          logRestHttpError(
            method: 'GET',
            uri: avatarUri,
            statusCode: response.statusCode,
          );
        }
      } catch (e, stackTrace) {
        // 发送头像下载失败继续显示通知
        logRestRequestError(
          method: 'GET',
          uri: avatarUri,
          error: e,
          stackTrace: stackTrace,
        );
      }
    }
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS ||
            defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux)) {
      final avatarPath = await cacheNotificationAvatarAttachment(
        notification.avatarUrl,
      );
      if (avatarPath != null) {
        if (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS) {
          darwinAttachments = [DarwinNotificationAttachment(avatarPath)];
        } else if (defaultTargetPlatform == TargetPlatform.windows) {
          windowsImages = [
            WindowsImage(
              Uri.file(avatarPath, windows: true),
              altText: notification.title,
              placement: WindowsImagePlacement.appLogoOverride,
              crop: WindowsImageCrop.circle,
            ),
          ];
        } else if (defaultTargetPlatform == TargetPlatform.linux) {
          linuxIcon = FilePathLinuxIcon(avatarPath);
        }
      }
    }
    final l10n = currentAppLocalizations();
    final androidDetails = AndroidNotificationDetails(
      'touchfish_notifications',
      l10n.notificationChannelName,
      channelDescription: l10n.notificationChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
    );
    final playSound = SettingsService.instance.getValue<bool>(
      'notificationSound',
      true,
    );
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        androidDetails.channelId,
        androidDetails.channelName,
        channelDescription: androidDetails.channelDescription,
        importance: androidDetails.importance,
        priority: androidDetails.priority,
        playSound: playSound,
        largeIcon: senderAvatar,
        visibility: _lockscreenVisibility,
        actions: notification.canReply
            ? buildInlineReplyActions(l10n)
            : null,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: playSound,
        threadIdentifier: notification.topic,
        attachments: darwinAttachments,
      ),
      macOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: playSound,
        threadIdentifier: notification.topic,
        attachments: darwinAttachments,
      ),
      linux: LinuxNotificationDetails(
        suppressSound: !playSound,
        icon: linuxIcon,
      ),
      windows: WindowsNotificationDetails(
        subtitle: notification.subtitle,
        audio: playSound ? null : WindowsNotificationAudio.silent(),
        images: windowsImages,
      ),
    );
    try {
      await _localNotifications.show(
        _stableId(notification.id),
        notification.title,
        notification.body,
        details,
        payload: notification.payload,
      );
      return true;
    } catch (error, stackTrace) {
      talker.error('Failed to show system notification', error, stackTrace);
      return false;
    }
  }

  int _stableId(String value) {
    var hash = 0;
    for (final unit in value.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return hash;
  }

  void _onNotificationResponse(NotificationResponse response) {
    if (response.actionId == 'reply') {
      unawaited(InlineReplyService.handle(response));
      return;
    }
    final payload = response.payload;
    if (payload != null) openRoute(AppNotification.parsePayload(payload).route);
  }

  void _onSettingsChanged() {
    if (!SettingsService.instance.getValue<bool>('inAppNotifications', true)) {
      clear();
    }
    // 分级设置变更时清空聚合并重建横幅
    _levelState.clear();
    _rebuildAggregatedBanners();
    if (!_localNotificationsReady &&
        SettingsService.instance.getValue<bool>('systemNotifications', true)) {
      // 通知系统尚未就绪（例如初始化曾失败），利用设置变更时机重试初始化。
      final router = _router;
      if (router != null) {
        unawaited(initialize(router));
      }
    }
    unawaited(_requestPermissionIfEnabled());
  }

  Future<void> _requestPermissionIfEnabled() async {
    if (_permissionRequested ||
        !SettingsService.instance.getValue<bool>('systemNotifications', true)) {
      return;
    }
    if (SettingsService.instance.getValue<bool>(
      PermissionCenter.notificationPromptedKey,
      false,
    )) {
      _permissionRequested = true;
      return;
    }
    _permissionRequested = true;
    await SettingsService.instance.setValue(
      PermissionCenter.notificationPromptedKey,
      true,
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }
}
