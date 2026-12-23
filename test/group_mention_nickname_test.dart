import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchfish_client/l10n/app_localizations.dart';
import 'package:touchfish_client/models/message_model.dart';
import 'package:touchfish_client/widgets/markdown_renderer.dart';

Widget _wrapMention(String data, Locale locale) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(useMaterial3: true),
    home: Scaffold(body: MarkdownRenderer(data: data)),
  );
}

void main() {
  test('server push sender_name overrides fallback sender name', () {
    final message = ChatMessage.fromServerMessage(
      {
        'event': 'message.plain',
        'content': 'hello',
        'sender': 'G1U2',
        'sender_name': '群里的昵称',
        'mid': 10,
        'room_id': 'G1',
        'group_id': 1,
        'title': '1',
      },
      myUid: 1,
      senderName: 'global-name',
    );
    expect(message.senderName, '群里的昵称');
  });

  test('server push falls back to provided sender name', () {
    final message = ChatMessage.fromServerMessage(
      {
        'event': 'message.plain',
        'content': 'hello',
        'sender': 'G1U2',
        'mid': 11,
        'room_id': 'G1',
        'group_id': 1,
        'title': '1',
      },
      myUid: 1,
      senderName: 'global-name',
    );
    expect(message.senderName, 'global-name');
  });

  test('message record parses sender_name', () {
    final message = ChatMessage.fromMessageRecord({
      'mid': 12,
      'sender_uid': 2,
      'content': 'hello',
      'content_type': 'plain',
      'send_time': 1.0,
      'sender_name': '群昵称',
    }, 1);
    expect(message.senderName, '群昵称');
  });

  for (final entry in const {'en': 'Mention All', 'zh': '所有人'}.entries) {
    testWidgets('everyone mention chip is localized (${entry.key})', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapMention('@everyone 开会了', Locale(entry.key)),
      );
      await tester.pumpAndSettle();
      expect(find.text('@${entry.value}'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('och everyone label is localized', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('och'));
    expect(l10n.mentionEveryoneLabel, '皆');
  });
}
