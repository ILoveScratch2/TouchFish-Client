import 'dart:convert';

import 'package:file_picker/file_picker.dart';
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

  group('long text clipboard paste', () {
    void mockClipboardText(String text) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.getData') {
          return <String, dynamic>{'text': text};
        }
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });
    }

    Future<void> pumpWithClipboard(
      WidgetTester tester, {
      required TextEditingController controller,
      int? maxMessageLength,
      void Function(PlatformFile, MessageType)? onFilePicked,
    }) async {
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
                maxMessageLength: maxMessageLength,
                onFilePicked: onFilePicked,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pump();
    }

    testWidgets(
      'pasting text exceeding maxMessageLength prompts and sends as file when confirmed',
      (tester) async {
        mockClipboardText('0123456789abc');
        final controller = TextEditingController();
        PlatformFile? pickedFile;
        MessageType? pickedType;

        await pumpWithClipboard(
          tester,
          controller: controller,
          maxMessageLength: 10,
          onFilePicked: (file, type) {
            pickedFile = file;
            pickedType = type;
          },
        );

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();

        expect(find.text('Pasted text exceeds message limit'), findsOneWidget);
        await tester.tap(find.text('Send as file'));
        await tester.pumpAndSettle();

        expect(controller.text, isEmpty);
        expect(pickedType, MessageType.file);
        expect(pickedFile, isNotNull);
        expect(utf8.decode(pickedFile!.bytes!), '0123456789abc');
        controller.dispose();
      },
    );

    testWidgets(
      'pasting text exceeding maxMessageLength inserts text when user chooses Paste as text',
      (tester) async {
        mockClipboardText('0123456789abc');
        final controller = TextEditingController();
        var pickedCount = 0;

        await pumpWithClipboard(
          tester,
          controller: controller,
          maxMessageLength: 10,
          onFilePicked: (_, _) => pickedCount++,
        );

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Paste as text'));
        await tester.pumpAndSettle();

        expect(controller.text, '0123456789abc');
        expect(pickedCount, 0);
        controller.dispose();
      },
    );

    testWidgets(
      'pasting text within maxMessageLength inserts directly without dialog',
      (tester) async {
        mockClipboardText('0123456789');
        final controller = TextEditingController();
        var pickedCount = 0;

        await pumpWithClipboard(
          tester,
          controller: controller,
          maxMessageLength: 10,
          onFilePicked: (_, _) => pickedCount++,
        );

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();

        expect(find.text('Pasted text exceeds message limit'), findsNothing);
        expect(controller.text, '0123456789');
        expect(pickedCount, 0);
        controller.dispose();
      },
    );

    testWidgets(
      'when files.upload is disabled, pasting long text does not prompt to upload as file',
      (tester) async {
        await FeatureFlags.instance.apply(
          const TfFeatureFlags({TfFeatureFlags.keyFilesUpload: false}),
        );
        addTearDown(FeatureFlags.instance.resetForTest);
        mockClipboardText('0123456789abc');
        final controller = TextEditingController();
        var pickedCount = 0;

        await pumpWithClipboard(
          tester,
          controller: controller,
          maxMessageLength: 10,
          onFilePicked: (_, _) => pickedCount++,
        );

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        final handled = await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();

        expect(handled, isTrue);
        expect(controller.text, '0123456789abc');
        expect(find.text('Pasted text exceeds message limit'), findsNothing);
        expect(pickedCount, 0);
        controller.dispose();
      },
    );
  });
}
