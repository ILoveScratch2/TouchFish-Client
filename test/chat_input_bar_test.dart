import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/l10n/app_localizations.dart';
import 'package:touchfish_client/models/message_model.dart';
import 'package:touchfish_client/models/settings_service.dart';
import 'package:touchfish_client/services/api/tf_api_client.dart';
import 'package:touchfish_client/services/feature_flags.dart';
import 'package:touchfish_client/widgets/chat_input_bar.dart';
import 'package:touchfish_client/widgets/ui/glass_surface.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await SettingsService.instance.init();
  });

  Future<void> pumpInput(
    WidgetTester tester,
    TextEditingController controller,
    VoidCallback onSend,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ChatInputBar(controller: controller, onSend: onSend),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
  }

  testWidgets('Enter mode sends with Enter and keeps Shift+Enter multiline', (
    tester,
  ) async {
    await SettingsService.instance.setValue('sendMode', 'enter');
    final controller = TextEditingController(text: 'hello');
    var sends = 0;
    await pumpInput(tester, controller, () => sends++);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(sends, 1);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(sends, 1);
    controller.dispose();
  });

  testWidgets('Ctrl+Enter mode supports Control and Command shortcuts', (
    tester,
  ) async {
    await SettingsService.instance.setValue('sendMode', 'ctrlEnter');
    final controller = TextEditingController(text: 'hello');
    var sends = 0;
    await pumpInput(tester, controller, () => sends++);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(sends, 0);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(sends, 1);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.numpadEnter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    expect(sends, 2);
    controller.dispose();
  });

  testWidgets('message text is explicitly left aligned', (tester) async {
    final controller = TextEditingController();
    await pumpInput(tester, controller, () {});

    expect(
      tester.widget<TextField>(find.byType(TextField)).textAlign,
      TextAlign.left,
    );
    controller.dispose();
  });

  testWidgets('Ctrl+V with enableClipboardUpload = true is handled', (
    tester,
  ) async {
    final controller = TextEditingController();
    var sends = 0;
    await pumpInput(tester, controller, () => sends++);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    final handled = await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

    expect(handled, true);
    expect(sends, 0);
    controller.dispose();
  });

  testWidgets('Ctrl+V with enableClipboardUpload = false is ignored', (
    tester,
  ) async {
    final controller = TextEditingController();
    var sends = 0;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ChatInputBar(
              controller: controller,
              onSend: () => sends++,
              enableClipboardUpload: false,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    final handled = await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

    expect(handled, true);
    controller.dispose();
  });

  testWidgets('Ctrl+Shift+V is not treated as clipboard paste', (
    tester,
  ) async {
    final controller = TextEditingController();
    var sends = 0;
    await pumpInput(tester, controller, () => sends++);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    final handled = await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

    expect(handled, false);
    expect(sends, 0);
    controller.dispose();
  });

  testWidgets('attachment button opens a bottom sheet with the four options', (
    tester,
  ) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      ProviderScope(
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
            body: ChatInputBar(controller: controller, onSend: () {}),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byTooltip('Attachment'));
    await tester.pumpAndSettle();

    expect(find.text('Pick Image'), findsOneWidget);
    expect(find.text('Pick Video'), findsOneWidget);
    expect(find.text('Pick Audio'), findsOneWidget);
    expect(find.text('Upload File'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('attachment entry is hidden when files.upload is disabled', (
    tester,
  ) async {
    await FeatureFlags.instance.apply(
      const TfFeatureFlags({TfFeatureFlags.keyFilesUpload: false}),
    );
    addTearDown(FeatureFlags.instance.resetForTest);
    final controller = TextEditingController();
    await tester.pumpWidget(
      ProviderScope(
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
            body: ChatInputBar(controller: controller, onSend: () {}),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(
      find.byTooltip('Attachment'),
      findsNothing,
      reason: 'when files.upload is disabled, the attachment button should not be visible 😭',
    );
    controller.dispose();
  });

  testWidgets('reply preview uses the glass surface like the input bar', (
    tester,
  ) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      ProviderScope(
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
            body: ChatInputBar(
              controller: controller,
              onSend: () {},
              actionMessage: ChatMessage(
                id: 'm1',
                mid: 1,
                text: 'quoted message',
                timestamp: DateTime(2026),
                isMe: false,
                senderName: 'Alice',
              ),
              onClearAction: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('reply-m1')), findsOneWidget);
    expect(find.byType(TFGlassSurface), findsNWidgets(2));
    controller.dispose();
  });
}
