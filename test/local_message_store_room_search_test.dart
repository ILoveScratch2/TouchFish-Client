import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/models/message_model.dart';
import 'package:touchfish_client/services/local_message_store_web.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalMessageStore.instance.configureScope('https://example.test', 1);
  });

  ChatMessage message(int mid, String text, {String room = 'U2'}) =>
      ChatMessage(
        id: '$mid',
        mid: mid,
        roomSeq: mid,
        text: text,
        timestamp: DateTime.fromMillisecondsSinceEpoch(mid),
        isMe: false,
      );

  test('searchInRoom only returns matching messages from that room', () async {
    final store = LocalMessageStore.instance;
    await store.saveMessages('U2', [
      message(1, '摸鱼快乐'),
      message(2, '今天不摸鱼'),
    ]);
    await store.saveMessages('U3', [message(10, '摸鱼摸鱼')]);

    final hits = await store.searchInRoom('U2', '摸鱼');

    expect(hits.map((m) => m.id).toList(), ['2', '1']);
  });

  test('searchInRoom respects limit and blank query', () async {
    final store = LocalMessageStore.instance;
    await store.saveMessages('U2', [
      message(1, 'abc one'),
      message(2, 'abc two'),
      message(3, 'abc three'),
    ]);

    final limited = await store.searchInRoom('U2', 'abc', limit: 2);
    expect(limited.map((m) => m.id).toList(), ['3', '2']);
    expect(await store.searchInRoom('U2', '   '), isEmpty);
  });
}
