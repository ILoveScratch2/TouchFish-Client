import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/l10n/app_localizations.dart';
import 'package:touchfish_client/models/file_attachment.dart';
import 'package:touchfish_client/models/settings_service.dart';
import 'package:touchfish_client/widgets/file_attachment_view.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'automaticPreviewMaxMiB': 10});
    await SettingsService.instance.init();
  });

  setUp(() async {
    await SettingsService.instance.setValue('automaticPreviewMaxMiB', 10);
    await SettingsService.instance.setValue('dataSavingMode', false);
  });

  testWidgets('renders text in very good inline preview', (
    tester,
  ) async {
    const content = 'first line\nsecond line';
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: FileAttachmentView(
                attachment: const FileAttachment(
                  hash: 'log-hash',
                  fileName: 'server.log',
                  fileSize: 22,
                  mimeType: 'text/plain',
                ),
                bytes: utf8.encode(content),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final selectable = tester.widget<SelectableText>(
      find.widgetWithText(SelectableText, content),
    );
    expect(selectable.style?.fontFamily, 'monospace');
    expect(selectable.style?.fontSize, 14);
    expect(find.text('server.log'), findsOneWidget);
    expect(tester.getSize(find.byType(SelectableText)).height, greaterThan(0));
  });

  test('decodeTextPreviewBytes returns full text for small UTF-8 input', () {
    final result = decodeTextPreviewBytes(utf8.encode('hello 你好'));
    expect(result.text, 'hello 你好');
    expect(result.truncated, isFalse);
  });

  test(
    'decodeTextPreviewBytes truncates oversized bytes without splitting UTF-8 or UTF-16 pairs',
    () {
      // '中' is 3 bytes in UTF-8; cutting maxBytes=5 must trim trailing incomplete sequence.
      final utf8Result = decodeTextPreviewBytes(
        utf8.encode('a中文b'),
        maxBytes: 5,
      );
      expect(utf8Result.text, 'a中');
      expect(utf8Result.truncated, isTrue);

      // '😀' is a UTF-16 surrogate pair (2 code units); cutting maxChars=2 must not leave a lone high surrogate.
      final utf16Result = decodeTextPreviewBytes(
        utf8.encode('a😀b'),
        maxChars: 2,
      );
      expect(utf16Result.text, 'a');
      expect(utf16Result.truncated, isTrue);
    },
  );

  testWidgets(
    'large text files stay collapsed by default and truncate when expanded',
    (tester) async {
      final largeBytes = Uint8List.fromList(
        List<int>.filled(kTextAutoPreviewMaxBytes + 4096, 0x41),
      );

      Widget buildWidget() => ProviderScope(
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 360,
                child: FileAttachmentView(
                  attachment: FileAttachment(
                    hash: 'huge-log',
                    fileName: 'huge.log',
                    fileSize: largeBytes.length,
                    mimeType: 'text/plain',
                  ),
                  bytes: largeBytes,
                ),
              ),
            ),
          ),
        ),
      );

      // Normal mode: stays collapsed as a card.
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();
      expect(find.byType(SelectableText), findsNothing);
      expect(find.byTooltip('Preview'), findsOneWidget);

      // Data-saving mode with local bytes: still stays collapsed for large text files.
      await SettingsService.instance.setValue('dataSavingMode', true);
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();
      expect(find.byType(SelectableText), findsNothing);
      expect(find.byTooltip('Preview'), findsOneWidget);

      // Tap preview: expands truncated content with notice.
      await tester.tap(find.byTooltip('Preview'));
      await tester.pumpAndSettle();

      final selectable = tester.widget<SelectableText>(
        find.byType(SelectableText),
      );
      expect(selectable.data?.length, kTextPreviewMaxChars);
      expect(
        find.text(
          'Preview truncated to keep scrolling smooth. Download the file to view full content.',
        ),
        findsOneWidget,
      );
    },
  );
}
