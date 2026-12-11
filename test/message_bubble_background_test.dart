import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchfish_client/l10n/app_localizations.dart';
import 'package:touchfish_client/models/message_model.dart';
import 'package:touchfish_client/widgets/message_bubble.dart';

/// 气泡底色
void main() {
  Future<ColorScheme> pumpBubble(
    WidgetTester tester, {
    required bool isMe,
  }) async {
    final message = ChatMessage(
      id: isMe ? 'mine' : 'peer',
      mid: isMe ? 1 : 2,
      text: 'hello',
      timestamp: DateTime(2026),
      isMe: isMe,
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
        home: Scaffold(body: MessageBubble(message: message)),
      ),
    );
    await tester.pump();

    return Theme.of(tester.element(find.byType(MessageBubble))).colorScheme;
  }

  /// 气泡本体底色
  List<Color> bubbleFills(WidgetTester tester) {
    return tester
        .widgetList<Container>(find.byType(Container))
        .map((container) => container.decoration)
        .whereType<BoxDecoration>()
        .where((decoration) => decoration.borderRadius is BorderRadius)
        .map((decoration) => decoration.color)
        .whereType<Color>()
        .toList();
  }

  testWidgets('own bubble is opaque and maintains its intended color', (tester) async {
    final scheme = await pumpBubble(tester, isMe: true);

    final expected = Color.alphaBlend(
      scheme.primaryContainer.withValues(alpha: 0.5),
      scheme.surface,
    );

    final fills = bubbleFills(tester);
    expect(fills, contains(expected));
    expect(
      expected.a,
      1.0,
      reason: 'The own bubble should be fully opaque to prevent background from showing through',
    );
  });

  testWidgets('peer bubble is also opaque', (tester) async {
    final scheme = await pumpBubble(tester, isMe: false);

    final fills = bubbleFills(tester);
    expect(fills, contains(scheme.surfaceContainer));
    expect(scheme.surfaceContainer.a, 1.0);
  });
}
