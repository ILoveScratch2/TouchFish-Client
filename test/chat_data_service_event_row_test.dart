import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/models/message_model.dart';
import 'package:touchfish_client/models/settings_service.dart';
import 'package:touchfish_client/services/chat_data_service.dart';
import 'package:touchfish_client/services/local_message_store.dart';

/// 事件行（撤回事件等）占用 room_seq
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

  ChatMessage peer(int mid, {int? seq}) => ChatMessage(
    id: '$mid',
    mid: mid,
    roomSeq: seq ?? mid,
    timestamp: DateTime.utc(2026, 1, 1, 12).add(Duration(seconds: mid)),
    isMe: false,
    senderUid: 1,
    senderName: 'Alice',
    text: 'm$mid',
    status: MessageStatus.sent,
    shouldAlert: true,
  );

  ChatMessage eventRow(int mid, {required int seq, required int targetMid}) =>
      ChatMessage(
        id: '$mid',
        mid: mid,
        roomSeq: seq,
        timestamp: DateTime.utc(2026, 1, 1, 12).add(Duration(seconds: mid)),
        isMe: false,
        senderUid: 1,
        senderName: 'Alice',
        text: '',
        contentType: 'event',
        eventKind: 'message.recalled',
        eventTargetMid: targetMid,
        status: MessageStatus.sent,
      );

  List<ChatMessage> cacheOf(ChatDataService chatData, String roomId) =>
      chatData.getMessageSnapshot(roomId);

  test('synced event rows are kept in cache for seq continuity', () {
    final chatData = ChatDataService.instance;
    chatData.processSyncedMessages('U1', [
      peer(1, seq: 1),
      eventRow(2, seq: 2, targetMid: 1),
      peer(3, seq: 3),
    ]);

    final cached = cacheOf(chatData, 'U1');
    // 缓存
    expect(cached.length, 3);
    expect([for (final m in cached) m.roomSeq], [1, 2, 3]);
    expect(cached[1].contentType, 'event');
    // 撤回事件被应用
    expect(cached.firstWhere((m) => m.mid == 1).isDeleted, isTrue);
  });

  test('event rows do not count as unread', () {
    final chatData = ChatDataService.instance;
    chatData.processSyncedMessages('U1', [
      peer(1, seq: 1),
      eventRow(2, seq: 2, targetMid: 1),
    ]);

    final unread = chatData.rooms
        .firstWhere((room) => room.id == 'U1')
        .unreadCount;
    expect(unread, 1); // 只有真实消息计未读
  });

  test('event rows keep cache contiguous when arriving late (gap fill)', () {
    final chatData = ChatDataService.instance;
    // 先只有 1、3 旧数据空洞
    // 后补 event 行 seq=2
    chatData.processSyncedMessages('U1', [peer(1, seq: 1), peer(3, seq: 3)]);
    chatData.processSyncedMessages('U1', [eventRow(2, seq: 2, targetMid: 1)]);

    final cached = cacheOf(chatData, 'U1');
    expect(cached.length, 3);
    expect([for (final m in cached) m.roomSeq], [1, 2, 3]);
  });
}
