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
    await SettingsService.instance.setValue('inAppNotifications', false);
  });

  tearDown(() {
    LocalMessageStore.instance.clearScope();
  });

  ChatMessage msg(int mid, int seq) => ChatMessage(
    id: '$mid',
    mid: mid,
    roomSeq: seq,
    timestamp: DateTime.utc(2026, 1, 1, 12).add(Duration(seconds: mid)),
    isMe: false,
    senderUid: 1,
    senderName: 'Alice',
    text: 'm$mid',
    status: MessageStatus.sent,
    shouldAlert: false,
  );

  test('serverSeqRenumbered detects mid with different seq', () {
    final cached = [msg(1, 1), msg(2, 5), msg(3, 3)];
    expect(
      ChatDataService.serverSeqRenumbered(cached, [msg(2, 2)]),
      isTrue,
    );
    // seq 相同
    // 不是重编
    expect(
      ChatDataService.serverSeqRenumbered(cached, [msg(2, 5), msg(4, 6)]),
      isFalse,
    );
    // 新消息
    // 不是重编
    expect(ChatDataService.serverSeqRenumbered(cached, [msg(9, 9)]), isFalse);
    // 空列表
    // false
    expect(ChatDataService.serverSeqRenumbered(cached, <ChatMessage>[]), isFalse);
  });

  test('mergeHistoryWindow rebuilds cache instead of dropping renamed rows',
      () async {
    final chatData = ChatDataService.instance;
    // 本地缓存
    chatData.mergeHistoryWindow('U1', [msg(1, 1), msg(3, 3), msg(2, 5)]);
    expect(
      chatData.getMessages('U1').map((m) => m.roomSeq).toList(),
      [1, 3, 5],
    );

    // 服务器重编后的窗口
    //mid=2 回到 seq 2
    chatData.mergeHistoryWindow('U1', [msg(1, 1), msg(2, 2), msg(3, 3)]);

    // 缓存按服务器新编号重建，无断层
    final messages = chatData.getMessages('U1');
    expect(messages.map((m) => m.mid).toList(), [1, 2, 3]);
    expect(messages.map((m) => m.roomSeq).toList(), [1, 2, 3]);
  });

  test('mergeHistoryWindow is a no-op merge when seq space is unchanged',
      () async {
    final chatData = ChatDataService.instance;
    chatData.mergeHistoryWindow('U1', [msg(1, 1), msg(2, 2)]);
    // 新消息正常并入
    chatData.mergeHistoryWindow('U1', [msg(3, 3)]);
    expect(
      chatData.getMessages('U1').map((m) => m.mid).toList(),
      [1, 2, 3],
    );
  });

  test('seq renumber drops stale peer-read watermark (no false read)', () {
    final chatData = ChatDataService.instance;
    // 旧编号空间缓存 + 旧编号的对方已读
    chatData.mergeHistoryWindow('U1', [msg(1, 1), msg(2, 5)]);
    chatData.applyPeerReadReceipt('U1', 50);
    expect(chatData.peerReadSeq('U1'), 50);

    // 服务器重编后的窗口
    chatData.mergeHistoryWindow('U1', [msg(1, 1), msg(2, 2)]);

    // 重编重建会清旧编号水位
    expect(chatData.peerReadSeq('U1'), isNull);
    expect(chatData.getMessages('U1').map((m) => m.roomSeq).toList(), [1, 2]);

    // 重编后的新
    chatData.applyPeerReadReceipt('U1', 1);
    expect(chatData.peerReadSeq('U1'), 1);
  });

  test('handleSyncSeqSpaceRenumbered drops stale cache and watermarks',
      () async {
    final chatData = ChatDataService.instance;
    chatData.mergeHistoryWindow('U1', [msg(1, 1), msg(2, 5)]);
    chatData.applyPeerReadReceipt('U1', 50);

    await chatData.handleSyncSeqSpaceRenumbered('U1');

    // 旧编号缓存与水位作废（后续按最新一页重建）
    expect(chatData.getMessages('U1'), isEmpty);
    expect(chatData.peerReadSeq('U1'), isNull);
  });
}
