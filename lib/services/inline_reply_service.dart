import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/app_notification.dart';
import '../utils/talker.dart';
import 'api/tf_api_client.dart';
import 'auth_state.dart';

class InlineReplyService {
  InlineReplyService._();

  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static bool _notificationsInitialized = false;

  static Future<void> _ensureNotificationsInitialized() async {
    if (_notificationsInitialized) return;
    await _notifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
    );
    _notificationsInitialized = true;
  }

  /// 解析快捷回复所需的凭据
  ///
  /// 通知栏动作可能在后台 isolate（见 onNotificationActionBackground）
  @visibleForTesting
  static Future<({int uid, String token})?> resolveCredentials() async {
    final auth = AuthState.instance;
    if (auth.uid == null && auth.rememberedUid == null) {
      try {
        await auth.init();
      } catch (e) {
        talker.warning('InlineReplyService: AuthState.init failed: $e');
        return null;
      }
    }
    final uid = auth.uid ?? auth.rememberedUid;
    final token = auth.token;
    if (uid == null || token == null || token.isEmpty) return null;
    return (uid: uid, token: token);
  }

  static Future<bool> handle(NotificationResponse response) async {
    final input = response.input?.trim();
    final payload = response.payload;
    if (response.actionId != 'reply' ||
        input == null ||
        input.isEmpty ||
        payload == null) {
      return false;
    }

    final target = AppNotification.parsePayload(payload);
    final roomId = target.roomId;
    if (roomId == null ||
        !(roomId.startsWith('U') || roomId.startsWith('G'))) {
      return false;
    }

    final credentials = await resolveCredentials();
    if (credentials == null) return false;

    final result = await TfApiClient.instance.sendMessage(
      credentials.uid,
      '',
      recipient: roomId,
      content: input,
      clientMid: 'c${DateTime.now().microsecondsSinceEpoch}',
    );
    if (result == null) return false;

    final notificationId = response.id;
    if (notificationId != null) {
      await _ensureNotificationsInitialized();
      await _notifications.cancel(notificationId);
    }
    return true;
  }
}
