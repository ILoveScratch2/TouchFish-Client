import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/l10n/app_localizations.dart';
import 'package:touchfish_client/models/settings_service.dart';
import 'package:touchfish_client/widgets/chat_input_bar.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await SettingsService.instance.init();
  });

  setUp(() {
    ChatInputBar.debugForceAutofocusSupported = true;
  });

  tearDown(() {
    ChatInputBar.debugForceAutofocusSupported = null;
  });

  Future<void> pumpBar(
    WidgetTester tester, {
    required TextEditingController controller,
    required String roomId,
    required bool autofocus,
  }) async {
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
              roomId: roomId,
              controller: controller,
              onSend: () {},
              autofocus: autofocus,
            ),
          ),
        ),
      ),
    );
    // 首帧后再 pump 一次，跑完 requestFocus 的 post-frame 回调
    await tester.pump();
  }

  bool inputHasFocus(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).focusNode?.hasFocus ??
      false;

  testWidgets('autofocus focuses the chat input on open', (tester) async {
    final controller = TextEditingController();
    await pumpBar(
      tester,
      controller: controller,
      roomId: 'U1',
      autofocus: true,
    );

    expect(inputHasFocus(tester), isTrue);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('input stays unfocused without autofocus', (tester) async {
    final controller = TextEditingController();
    await pumpBar(
      tester,
      controller: controller,
      roomId: 'U1',
      autofocus: false,
    );

    expect(inputHasFocus(tester), isFalse);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('non-desktop keeps the keyboard closed on open', (tester) async {
    ChatInputBar.debugForceAutofocusSupported = false;
    final controller = TextEditingController();
    await pumpBar(
      tester,
      controller: controller,
      roomId: 'U1',
      autofocus: true,
    );

    expect(inputHasFocus(tester), isFalse);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('switching room re-focuses the chat input', (tester) async {
    final controller = TextEditingController();
    await pumpBar(
      tester,
      controller: controller,
      roomId: 'U1',
      autofocus: true,
    );
    expect(inputHasFocus(tester), isTrue);

    FocusManager.instance.primaryFocus?.unfocus();
    // 失焦后贴纸/表情自动补全会挂一个延迟收起定时器，跑完再断言
    await tester.pump(const Duration(milliseconds: 300));
    expect(inputHasFocus(tester), isFalse);

    await pumpBar(
      tester,
      controller: controller,
      roomId: 'U2',
      autofocus: true,
    );
    expect(inputHasFocus(tester), isTrue);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });
}
