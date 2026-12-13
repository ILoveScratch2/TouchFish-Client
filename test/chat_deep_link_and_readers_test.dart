import 'package:flutter_test/flutter_test.dart';
import 'package:touchfish_client/models/app_notification.dart';
import 'package:touchfish_client/models/notification_model.dart';
import 'package:touchfish_client/services/api/tf_api_client.dart';

void main() {
  group('notification deep link', () {
    NotificationInfo messageNotification({int? mid, String? roomId}) {
      return NotificationInfo(
        timeStamp: DateTime.now().millisecondsSinceEpoch / 1000,
        event: 'message.private',
        title: '新消息',
        content: 'hi',
        senderRaw: 'U42',
        mid: mid,
        roomId: roomId,
      );
    }

    test('a message notification lands on that exact message', () {
      final route = AppNotification.routeFor(
        messageNotification(mid: 9001, roomId: 'U42'),
      );
      // 只进会话的话，用户还得自己在长历史里找
      expect(route, '/chat/U42?mid=9001');
    });

    test('a notification without mid still opens the room', () {
      final route = AppNotification.routeFor(
        messageNotification(roomId: 'U42'),
      );
      expect(route, '/chat/U42');
    });
  });

  group('read receipt readers', () {
    test('parses the reader list the server now returns', () {
      final receipt = TfReadReceipt.fromJson({
        'hidden': false,
        'read_count': 2,
        'readers': [
          {'uid': 7, 'name': 'alice'},
          {'uid': 9, 'name': 'bob'},
        ],
      });
      expect(receipt.readCount, 2);
      expect(receipt.readers.map((r) => r.uid), [7, 9]);
      expect(receipt.readers.first.name, 'alice');
    });

    test('tolerates older servers that only send a count', () {
      final receipt = TfReadReceipt.fromJson({
        'hidden': false,
        'read_count': 3,
      });
      expect(receipt.readCount, 3);
      expect(receipt.readers, isEmpty);
    });
  });
}
