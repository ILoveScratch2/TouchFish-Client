import 'package:flutter_test/flutter_test.dart';
import 'package:touchfish_client/models/forum_model.dart';

void main() {
  group('parseForumTime', () {
    test('parses Unix second timestamp string correctly', () {
      final parsed = parseForumTime('1700000000');
      expect(parsed.millisecondsSinceEpoch, 1700000000 * 1000);
    });

    test('parses Unix millisecond timestamp string correctly', () {
      final parsed = parseForumTime('1700000000123');
      expect(parsed.millisecondsSinceEpoch, 1700000000123);
    });

    test('parses numeric Unix timestamp correctly', () {
      final parsed = parseForumTime(1700000000);
      expect(parsed.millisecondsSinceEpoch, 1700000000 * 1000);
    });

    test('parses ISO-8601 string correctly', () {
      final parsed = parseForumTime('2024-01-02T03:04:05.000Z');
      expect(parsed.toUtc().year, 2024);
      expect(parsed.toUtc().month, 1);
      expect(parsed.toUtc().day, 2);
    });

    test('returns epoch instead of throwing when parsing fails', () {
      // 回归：原先用 DateTime.parse，遇到非 ISO 字符串会抛 FormatException
      expect(
        () => parseForumTime('not-a-date'),
        returnsNormally,
      );
      expect(parseForumTime('not-a-date').millisecondsSinceEpoch, 0);
      expect(parseForumTime(null).millisecondsSinceEpoch, 0);
      expect(parseForumTime('').millisecondsSinceEpoch, 0);
    });

    test('Forum.fromJson handles Unix timestamp without crashing', () {
      expect(
        () => Forum.fromJson({
          'id': '1',
          'name': '论坛',
          'description': 'd',
          'is_public': true,
          'is_community': true,
          'created_by_uid': '0',
          'created_at': '1700000000',
          'updated_at': '1700000000',
        }),
        returnsNormally,
      );
    });

    test('ForumComment.fromJson handles Unix timestamp without crashing', () {
      expect(
        () => ForumComment.fromJson({
          'id': 'c1',
          'post_id': 'p1',
          'author_uid': '0',
          'content': 'hi',
          'created_at': '1700000000',
          'updated_at': '1700000000',
        }),
        returnsNormally,
      );
    });
  });
}
