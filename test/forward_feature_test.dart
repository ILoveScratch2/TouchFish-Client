import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/l10n/app_localizations.dart';
import 'package:touchfish_client/models/chat_model.dart';
import 'package:touchfish_client/models/message_model.dart';
import 'package:touchfish_client/models/settings_service.dart';
import 'package:touchfish_client/services/api/tf_api_client.dart';
import 'package:touchfish_client/services/feature_flags.dart';
import 'package:touchfish_client/utils/message_text.dart';
import 'package:touchfish_client/widgets/file_attachment_view.dart';
import 'package:touchfish_client/widgets/message_bubble.dart';
import 'package:touchfish_client/widgets/redirect_message_view.dart';

const String _hash = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

String _forwardPayload({
  String contentType = 'plain',
  String content = 'forwarded body',
  String? fileHash,
  String? fileName,
}) {
  return jsonEncode({
    'version': 1,
    'kind': 'forward',
    'source_mid': 42,
    'source_room': {'type': 'group', 'id': 'G4', 'name': 'Dev'},
    'source_room_id': 'G4',
    'sender_uid': 7,
    'sender_name': 'Alice',
    'forwarded_by': 2,
    'send_time': 1700000000,
    'content_type': contentType,
    'content': content,
    'file_hash': fileHash,
    'file_name': fileName,
    'duration': null,
  });
}

Widget _bubbleApp(ChatMessage message) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: MessageBubble(message: message)),
  );
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await SettingsService.instance.init();
  });

  setUp(() {
    FeatureFlags.instance.resetForTest();
  });

  group('single forward', () {
    test('parses plain forwarded snapshot from history', () {
      final message = ChatMessage.fromMessageRecord({
        'mid': 700,
        'sender_uid': 2,
        'content': _forwardPayload(),
        'content_type': 'forward',
        'send_time': 100,
        'forwarded': 42,
      }, 2);

      expect(message.contentType, 'forward');
      expect(message.type, MessageType.text);
      expect(message.text, 'forwarded body');
      expect(message.forwardedMid, 42);
      expect(message.forwardedMessage?.sourceMid, 42);
      expect(message.forwardedMessage?.senderName, 'Alice');
      expect(message.forwardedMessage?.sourceRoomName, 'Dev');
      expect(message.forwardPreview, isNull);
      expect(messagePlainText(message, _l10n()), 'forwarded body');
    });

    test('parses forwarded file snapshot into media message', () {
      final message = ChatMessage.fromMessageRecord({
        'mid': 701,
        'sender_uid': 2,
        'content': _forwardPayload(
          contentType: 'file',
          content: '',
          fileHash: _hash,
          fileName: 'photo.png',
        ),
        'content_type': 'forward',
        'send_time': 100,
        'forwarded': 43,
      }, 2);

      expect(message.contentType, 'forward');
      expect(message.type, MessageType.image);
      expect(message.media?.fileHash, _hash);
      expect(message.media?.fileName, 'photo.png');
      expect(message.forwardedMessage?.contentType, 'file');
    });

    test('composite forward keeps only marker and drops inner content', () {
      final message = ChatMessage.fromMessageRecord({
        'mid': 702,
        'sender_uid': 2,
        'content': _forwardPayload(
          contentType: 'redirect',
          content: '',
        ),
        'content_type': 'forward',
        'send_time': 100,
        'forwarded': 44,
      }, 2);

      expect(message.contentType, 'forward');
      expect(message.text, isEmpty);
      expect(message.forwardedMessage?.contentType, 'redirect');
      expect(messagePlainText(message, _l10n()), 'Merged forwarded message');
    });

    test('forward snapshot survives json cache round-trip', () {
      final message = ChatMessage.fromMessageRecord({
        'mid': 703,
        'sender_uid': 2,
        'content': _forwardPayload(),
        'content_type': 'forward',
        'send_time': 100,
        'forwarded': 42,
      }, 2);
      final restored = ChatMessage.fromJson(message.toJson(), activeUid: 2);
      expect(restored.contentType, 'forward');
      expect(restored.text, 'forwarded body');
      expect(restored.forwardedMessage?.senderName, 'Alice');
      expect(restored.forwardedMessage?.sourceMid, 42);
    });

    test('server realtime message.forward parses snapshot', () {
      final message = ChatMessage.fromServerMessage({
        'event': 'message.forward',
        'mid': 704,
        'sender': 'U7',
        'content': _forwardPayload(),
        'content_type': 'forward',
        'send_time': '1700000000',
        'forwarded': 42,
      }, myUid: 2, senderName: 'Alice');

      expect(message.type, MessageType.text);
      expect(message.text, 'forwarded body');
      expect(message.isMe, isFalse);
      expect(message.forwardedMessage?.senderUid, 7);
    });

    testWidgets('renders forward marker and body', (tester) async {
      final message = ChatMessage.fromMessageRecord({
        'mid': 705,
        'sender_uid': 2,
        'content': _forwardPayload(),
        'content_type': 'forward',
        'send_time': 100,
        'forwarded': 42,
      }, 2);
      await tester.pumpWidget(_bubbleApp(message));
      await tester.pumpAndSettle();
      expect(find.text('Forwarded from Alice'), findsOneWidget);
      expect(find.textContaining('forwarded body'), findsWidgets);
    });

    testWidgets('renders composite forward placeholder', (tester) async {
      final message = ChatMessage.fromMessageRecord({
        'mid': 706,
        'sender_uid': 2,
        'content': _forwardPayload(contentType: 'redirect', content: ''),
        'content_type': 'forward',
        'send_time': 100,
        'forwarded': 42,
      }, 2);
      await tester.pumpWidget(_bubbleApp(message));
      await tester.pumpAndSettle();
      expect(find.text('Forwarded from Alice'), findsOneWidget);
      expect(find.text('Merged forwarded message'), findsOneWidget);
    });
  });

  group('merged forward non-text entries', () {
    test('parses file entry metadata', () {
      final preview = MergedForwardPreview.parse(
        jsonEncode({
          'version': 2,
          'kind': 'history_segment',
          'source_room': {'type': 'group', 'id': 'G4', 'name': 'Dev'},
          'message_count': 2,
          'messages': [
            {'mid': 1, 'sender_uid': 7, 'content_type': 'plain', 'content': 'hi'},
            {
              'mid': 2,
              'sender_uid': 8,
              'content_type': 'file',
              'content': '',
              'file_hash': _hash,
              'file_name': 'clip.mp4',
              'duration': 3200,
            },
          ],
        }),
      );
      expect(preview, isNotNull);
      expect(preview!.messages[1].contentType, 'file');
      expect(preview.messages[1].fileHash, _hash);
      expect(preview.messages[1].fileName, 'clip.mp4');
      expect(preview.messages[1].durationMs, 3200);
    });

    testWidgets('renders composite entry as marker only', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: RedirectEntryBody(
              entry: const MergedForwardEntry(
                mid: 9,
                senderUid: 7,
                contentType: 'redirect',
                content: '',
              ),
              textColor: Colors.black,
            ),
          ),
        ),
      );
      expect(find.text('Merged forwarded message'), findsOneWidget);
    });

    testWidgets('file entry in forward record uses full attachment preview', (
      tester,
    ) async {
      final entry = MergedForwardEntry(
        mid: 10,
        senderUid: 7,
        contentType: 'file',
        fileHash: _hash,
        fileName: 'photo.png',
        durationMs: 1500,
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: RedirectEntryBody(entry: entry, textColor: Colors.black),
          ),
        ),
      );
      await tester.pump();
      final view = tester.widget<FileAttachmentView>(
        find.byType(FileAttachmentView),
      );
      expect(view.attachment.hash, _hash);
      expect(view.attachment.fileName, 'photo.png');
      expect(view.compact, isFalse);
      expect(view.durationMs, 1500);
    });
  });

  group('forward feature flag', () {
    test('defaults on and can be turned off by server flags', () async {
      expect(const TfFeatureFlags().forward, isTrue);
      await FeatureFlags.instance.apply(
        const TfFeatureFlags({TfFeatureFlags.keyForward: false}),
      );
      expect(FeatureFlags.instance.forward, isFalse);
    });

    test('chat list preview maps forward content type to label', () {
      final item = TfChatListItem.fromJson({
        'room_id': 'G4',
        'room_type': 'group',
        'last_content_type': 'forward',
        'last_content': _forwardPayload(),
      });
      expect(item.lastMessageType, MessageType.forward);
      final room = ChatRoom(
        id: 'G4',
        name: 'Dev',
        type: ChatType.group,
        lastMessage: item.visibleLastContent,
        lastMessageType: item.lastMessageType,
      );
      expect(roomPreviewText(room, _l10n()), 'Forwarded message');
    });

    testWidgets('forward action hidden when feature flag is off', (
      tester,
    ) async {
      await FeatureFlags.instance.apply(
        const TfFeatureFlags({TfFeatureFlags.keyForward: false}),
      );
      var forwarded = 0;
      final message = ChatMessage(
        id: 'f1',
        mid: 11,
        senderUid: 1,
        text: 'not forwardable now',
        timestamp: DateTime(2026),
        isMe: false,
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MessageBubble(
              message: message,
              onForward: (_) => forwarded++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.longPress(find.text('not forwardable now'));
      await tester.pumpAndSettle();
      expect(find.text('Forward'), findsNothing);
      expect(forwarded, 0);
    });
  });
}

AppLocalizations _l10n() => lookupAppLocalizations(const Locale('en'));
