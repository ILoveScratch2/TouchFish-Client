import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/models/message_model.dart';
import 'package:touchfish_client/models/settings_service.dart';
import 'package:touchfish_client/services/chat_data_service.dart';
import 'package:touchfish_client/services/local_message_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await SettingsService.instance.init();
  });

  setUp(() async {
    await ChatDataService.instance.reset();
    LocalMessageStore.instance.configureScope('https://example.test', 100);
    await SettingsService.instance.setValue('inAppNotifications', false);
    await SettingsService.instance.setValue('maxCachedMessagesTotal', 10);
  });

  tearDown(() async {
    await SettingsService.instance.setValue('maxCachedMessagesTotal', 5000);
    LocalMessageStore.instance.clearScope();
  });

  ChatMessage incoming(int mid) => ChatMessage(
    id: '$mid',
    mid: mid,
    roomSeq: mid,
    timestamp: DateTime.utc(2026, 1, 1, 12).add(Duration(seconds: mid)),
    isMe: false,
    senderUid: 1,
    senderName: 'Alice',
    text: 'm$mid',
    status: MessageStatus.sent,
    shouldAlert: false,
  );

  test('message cache evicts least recently used rooms over total budget', () {
    final chatData = ChatDataService.instance;
    for (var i = 1; i <= 5; i++) {
      chatData.deliverIncomingMessage('U1', incoming(i));
    }
    for (var i = 6; i <= 10; i++) {
      chatData.deliverIncomingMessage('U2', incoming(i));
    }
    for (var i = 11; i <= 15; i++) {
      chatData.deliverIncomingMessage('U3', incoming(i));
    }

    // 总预算 10 条
    // U1 最久未访问，整间淘汰；U2/U3 各保留 5 条。
    expect(chatData.getMessages('U1'), isEmpty);
    expect(chatData.getMessages('U2'), hasLength(5));
    expect(chatData.getMessages('U3'), hasLength(5));
  });

  test('message cache keeps a single room within per-room cap', () async {
    final chatData = ChatDataService.instance;
    await SettingsService.instance.setValue('maxCachedMessagesTotal', 5000);
    for (var i = 1; i <= 5; i++) {
      chatData.deliverIncomingMessage('U1', incoming(i));
    }

    expect(chatData.getMessages('U1'), hasLength(5));
  });
}
