import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/models/message_model.dart';
import 'package:touchfish_client/models/settings_service.dart';
import 'package:touchfish_client/services/chat_data_service.dart';
import 'package:touchfish_client/services/local_message_store.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await SettingsService.instance.init();
  });

  setUp(() async {
    await ChatDataService.instance.reset();
    LocalMessageStore.instance.configureScope('https://example.test', 100);
  });

  tearDown(() {
    LocalMessageStore.instance.clearScope();
  });

  ChatMessage mine(
    String clientMid, {
    int? mid,
    MessageStatus status = MessageStatus.pending,
  }) => ChatMessage(
    id: mid?.toString() ?? clientMid,
    mid: mid,
    clientMid: clientMid,
    roomSeq: mid,
    timestamp: DateTime.utc(2026, 1, 1, 12),
    isMe: true,
    status: status,
    senderUid: 1,
    senderName: 'me',
    text: 'hi',
  );

  test('counts pending and failed outgoing messages per room', () {
    final service = ChatDataService.instance;
    service.setMessages('U1', [
      mine('a'),
      mine('b', status: MessageStatus.failed),
      mine('c', mid: 12, status: MessageStatus.sent),
    ]);
    service.setMessages('U2', [
      mine('d', mid: 21, status: MessageStatus.sent),
    ]);

    final room1 = service.outgoingStatusFor('U1');
    expect(room1.pending, 1);
    expect(room1.failed, 1);

    // 全部发出去的房间不该显示"发送中"
    final room2 = service.outgoingStatusFor('U2');
    expect(room2.pending, 0);
    expect(room2.failed, 0);

    // 未加载缓存的房间：不能凭空报错
    final unknown = service.outgoingStatusFor('G999');
    expect(unknown.pending, 0);
    expect(unknown.failed, 0);
  });
}
