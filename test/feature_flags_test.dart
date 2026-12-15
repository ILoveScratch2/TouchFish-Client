import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/services/api/tf_api_client.dart';
import 'package:touchfish_client/services/feature_flags.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FeatureFlags.instance.resetForTest();
  });

  group('TfFeatureFlags', () {
    test('未下发的键一律视为开启', () {
      const flags = TfFeatureFlags();
      expect(flags.privateChat, isTrue);
      expect(flags.groupChat, isTrue);
      expect(flags.groupCreate, isTrue);
      expect(flags.groupJoin, isTrue);
      expect(flags.groupManage, isTrue);
      expect(flags.friendRequest, isTrue);
      expect(flags.friendBlock, isTrue);
      expect(flags.readReceipt, isTrue);
      expect(flags.editMessage, isTrue);
      expect(flags.recallMessage, isTrue);
      expect(flags.forum, isTrue);
      expect(flags.forumCreate, isTrue);
      expect(flags.forumPost, isTrue);
      expect(flags.forumComment, isTrue);
      expect(flags.forumModerate, isTrue);
      expect(flags.sticker, isTrue);
      expect(flags.stickerCreate, isTrue);
      expect(flags.stickerUpload, isTrue);
      expect(flags.announcement, isTrue);
      expect(flags.ticketReport, isTrue);
      expect(flags.ticketConsult, isTrue);
      expect(flags.ticketAppeal, isTrue);
      expect(flags.filesUpload, isTrue);
      expect(flags.filesAvatar, isTrue);
      expect(flags.searchMessage, isTrue);
      expect(flags.searchUser, isTrue);
      expect(flags.searchGroup, isTrue);
      expect(flags.presence, isTrue);
      // 未来版本新增的开关：本端不认识也按开启处理，不会把功能藏掉
      expect(flags.isEnabled('future_group.some_flag'), isTrue);
    });

    test('from bool tree to flat point-separated keys', () {
      final flags = TfFeatureFlags.fromJson({
        'chat': {'private_chat': false, 'group_chat': true},
        'forum': false,
        'forum_ops': {'post': false},
        'tickets': {'report': false},
        'files': {'upload': false, 'avatar': true},
      });

      expect(flags.privateChat, isFalse);
      expect(flags.groupChat, isTrue);
      expect(flags.forum, isFalse);
      expect(flags.forumPost, isFalse);
      expect(flags.forumCreate, isTrue, reason: 'when the sub-flag is not specified, it defaults to enabled');
      expect(flags.ticketReport, isFalse);
      expect(flags.filesUpload, isFalse);
      expect(flags.filesAvatar, isTrue);
    });

    test('toJson restores the nested structure expected by the server', () {
      const flags = TfFeatureFlags({
        'chat.private_chat': false,
        'forum': true,
        'forum_ops.post': false,
      });
      final json = flags.toJson();
      expect((json['chat'] as Map)['private_chat'], isFalse);
      expect(json['forum'], isTrue);
      expect((json['forum_ops'] as Map)['post'], isFalse);
    });

    test('unknown keys round-trip: old clients do not lose new flags when saving settings', () {
      final flags = TfFeatureFlags.fromJson({
        'chat': {'private_chat': true},
        'future_group': {'alpha': false},
      });
      expect(flags.values['future_group.alpha'], isFalse);

      final out = flags.toJson();
      expect((out['future_group'] as Map)['alpha'], isFalse);
      expect((out['chat'] as Map)['private_chat'], isTrue);
    });

    test('withValue only changes one key, leaving others including unknown keys untouched', () {
      final base = TfFeatureFlags.fromJson({
        'chat': {'edit_message': false, 'read_receipt': true},
        'future_group': {'alpha': true},
      });

      final next = base.withValue(TfFeatureFlags.keyGroupCreate, false);

      expect(
        next.editMessage,
        isFalse,
        reason: 'Reason: the edit_message flag should remain unchanged when other flags are modified',
      );
      expect(next.readReceipt, isTrue);
      expect(next.groupCreate, isFalse);
      expect(next.values['future_group.alpha'], isTrue);
    });

    test('sameAs compares by content rather than by reference', () {
      final a = TfFeatureFlags.fromJson({
        'chat': {'private_chat': false},
        'forum': true,
      });
      final b = TfFeatureFlags.fromJson({
        'forum': true,
        'chat': {'private_chat': false},
      });
      expect(a.sameAs(b), isTrue);
      expect(a.sameAs(a.withValue(TfFeatureFlags.keyForum, false)), isFalse);
    });

    test('Built-in fallback specs match accessor keys', () {
      for (final spec in TfFeatureSpec.legacyDefaults) {
        // All keys in the fallback specs must be readable by the accessors, otherwise the management end may write values that the server does not recognize
        expect(const TfFeatureFlags().isEnabled(spec.key), isTrue);
      }
    });
  });

  group('FeatureFlags', () {
    test('apply updates accessors and notifies listeners', () async {
      final flags = FeatureFlags.instance;
      var notifications = 0;
      flags.addListener(() => notifications++);

      await flags.apply(
        TfFeatureFlags.fromJson({
          'chat': {'private_chat': false, 'group_chat': false},
          'forum': false,
        }),
      );

      expect(flags.privateChat, isFalse);
      expect(flags.groupChat, isFalse);
      expect(flags.groupCreate, isTrue);
      expect(flags.forum, isFalse);
      expect(notifications, 1);
    });

    test('does not notify when values have not changed', () async {
      final flags = FeatureFlags.instance;
      var notifications = 0;
      flags.addListener(() => notifications++);

      await flags.apply(const TfFeatureFlags());
      expect(notifications, 0, reason: '与默认一致时不应通知');
    });

    test('init reads the last cached values', () async {
      SharedPreferences.setMockInitialValues({
        'cached_feature_flags':
            '{"chat":{"private_chat":false,"group_chat":true,'
            '"edit_message":false},"forum":false,"sticker":true,'
            '"forum_ops":{"post":false}}',
      });
      FeatureFlags.instance.resetForTest();

      await FeatureFlags.instance.init();

      expect(FeatureFlags.instance.privateChat, isFalse);
      expect(FeatureFlags.instance.forum, isFalse);
      expect(FeatureFlags.instance.sticker, isTrue);
      expect(
        FeatureFlags.instance.editMessage,
        isFalse,
        reason: 'The edit permission turned off in the cache should not be overridden by the default value',
      );
      expect(FeatureFlags.instance.forumPost, isFalse);
    });

    test('apply writes back to cache, and a restart is equivalent to the same set of flags', () async {
      final flags = FeatureFlags.instance;
      final next = TfFeatureFlags.fromJson({
        'chat': {'recall_message': false},
        'search': {'message': false},
      });
      await flags.apply(next);

      FeatureFlags.instance.resetForTest();
      await FeatureFlags.instance.init();

      expect(FeatureFlags.instance.recallMessage, isFalse);
      expect(FeatureFlags.instance.searchMessage, isFalse);
      expect(FeatureFlags.instance.searchUser, isTrue);
    });
  });
}
