import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchfish_client/l10n/app_localizations.dart';
import 'package:touchfish_client/models/typing_status.dart';
import 'package:touchfish_client/theme/tokens.dart';
import 'package:touchfish_client/widgets/typing_indicator.dart';

void main() {
  Widget host(Widget child) => MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('typing indicator pill adjusts its width according to content and does not span the entire input bar', (tester) async {
    const availableWidth = 320.0;
    final statuses = [
      TypingStatus(
        uid: 1,
        scope: 'typing',
        updatedAt: DateTime(2026),
        timestamp: DateTime(2026),
      ),
    ];

    await tester.pumpWidget(
      host(
        SizedBox(
          width: availableWidth,
          child: TypingIndicator(typingStatuses: statuses),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final pills = find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).borderRadius ==
              TFRadius.pillRadius &&
          (widget.decoration as BoxDecoration).color != null,
    );

    expect(pills, findsOneWidget, reason: 'There should be exactly one pill-shaped background container');

    final width = tester.getSize(pills).width;
    expect(
      width,
      lessThan(availableWidth - TFSpace.xxl),
      reason: 'The pill should not span the entire input bar, it should only wrap the typing indicator text',
    );
    expect(width, greaterThan(40));
  });
}
