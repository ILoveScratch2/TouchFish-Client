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
  });

  tearDown(() {
    LocalMessageStore.instance.clearScope();
  });

  ChatMessage message(
    int mid, {
    int? seq,
    DateTime? at,
    bool isMe = false,
  }) => ChatMessage(
    id: '$mid',
    mid: mid,
    roomSeq: seq ?? mid,
    timestamp: at ?? DateTime.utc(2026, 1, 1, 12).add(Duration(seconds: mid)),
    isMe: isMe,
    senderUid: isMe ? 100 : 1,
    senderName: 'Alice',
    text: 'm$mid',
    status: MessageStatus.sent,
    shouldAlert: false,
  );

  String previewOf(ChatDataService chatData, String roomId) => chatData.rooms
      .firstWhere((room) => room.id == roomId)
      .lastMessage!;

  test('a late realtime message does not roll the preview back', () {
    final chatData = ChatDataService.instance;
    chatData.deliverIncomingMessage('U1', message(20));
    // 乱序/迟到
    chatData.deliverIncomingMessage(
      'U1',
      message(19, at: DateTime.utc(2026, 1, 1, 11, 59)),
    );

    expect(previewOf(chatData, 'U1'), 'm20');
  });

  test('synced messages in the same second still advance the preview', () {
    final chatData = ChatDataService.instance;
    final sameSecond = DateTime.utc(2026, 1, 1, 12);
    chatData.processSyncedMessages('U2', [
      message(40, at: sameSecond),
      message(41, at: sameSecond),
    ]);

    expect(previewOf(chatData, 'U2'), 'm41');
  });

  test('preview advances across realtime and synced paths WYF rao le wo bA', () {
    final chatData = ChatDataService.instance;
    final sameSecond = DateTime.utc(2026, 1, 1, 12);
    chatData.processSyncedMessages('U3', [message(50, at: sameSecond)]);
    chatData.deliverIncomingMessage('U3', message(51, at: sameSecond));

    expect(previewOf(chatData, 'U3'), 'm51');
  });

  test('history page merge advances the preview', () async {
    final chatData = ChatDataService.instance;
    // 本设备只收到 A、B 的推送
    chatData.deliverIncomingMessage('U4', message(1));
    chatData.deliverIncomingMessage('U4', message(2));
    expect(previewOf(chatData, 'U4'), 'm2');

    // 进入聊天时从服务端历史页拿到 A~D（C、D 从未推送过）
    final page = await chatData.refreshFirstPage(
      'U4',
      loadServer: () async => [
        message(4),
        message(3),
        message(2),
        message(1),
      ],
      loadLocal: () async => const [],
      sameAccount: () => true,
    );

    expect(page.messages.length, 4);
    final room = chatData.rooms.firstWhere((room) => room.id == 'U4');
    expect(room.lastMessage, 'm4');
    expect(room.lastMessageMid, 4);
    expect(room.lastMessageTime, message(4).timestamp);
  });

  test('recalling the latest message flags the preview as recalled', () {
    final chatData = ChatDataService.instance;
    chatData.deliverIncomingMessage('U5', message(60));
    chatData.markMessageRecalled(60, roomId: 'U5');

    final room = chatData.rooms.firstWhere((room) => room.id == 'U5');
    expect(room.lastMessage, isEmpty);
    expect(room.lastMessageRecalled, isTrue);

    // 新消息到达后预览恢复正常
    chatData.deliverIncomingMessage('U5', message(61));
    final after = chatData.rooms.firstWhere((room) => room.id == 'U5');
    expect(after.lastMessageRecalled, isFalse);
    expect(after.lastMessage, 'm61');
  });

  test('recalling an older message leaves the preview untouched', () {
    final chatData = ChatDataService.instance;
    chatData.deliverIncomingMessage('U6', message(70));
    chatData.deliverIncomingMessage('U6', message(71));
    chatData.markMessageRecalled(70, roomId: 'U6');

    final room = chatData.rooms.firstWhere((room) => room.id == 'U6');
    expect(room.lastMessageRecalled, isFalse);
    expect(room.lastMessage, 'm71');
  });

  test('history merge with a recalled tail flags the preview as recalled',
      () async {
    final chatData = ChatDataService.instance;
    chatData.deliverIncomingMessage('U7', message(80));
    final recalled = message(81).copyWith(isDeleted: true, text: '');

    await chatData.refreshFirstPage(
      'U7',
      loadServer: () async => [message(80), recalled],
      loadLocal: () async => const [],
      sameAccount: () => true,
    );

    final room = chatData.rooms.firstWhere((room) => room.id == 'U7');
    expect(room.lastMessage, isEmpty);
    expect(room.lastMessageRecalled, isTrue);
  });
}
