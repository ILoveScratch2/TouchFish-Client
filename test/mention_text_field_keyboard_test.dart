import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/l10n/app_localizations.dart';
import 'package:touchfish_client/models/settings_service.dart';
import 'package:touchfish_client/widgets/chat_input_bar.dart';
import 'package:touchfish_client/widgets/mention_text_field.dart';

const _users = [
  MentionUser(id: '1', username: 'alice'),
  MentionUser(id: '2', username: 'bob'),
  MentionUser(id: '3', username: 'alina'),
];

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await SettingsService.instance.init();
  });

  setUp(() async {
    await SettingsService.instance.setValue('sendMode', 'enter');
  });

  Future<void> pumpChatInput(
    WidgetTester tester,
    TextEditingController controller, {
    VoidCallback? onSend,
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
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ChatInputBar(
                controller: controller,
                mentionUsers: _users,
                onSend: onSend ?? () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
  }

  Future<void> typeAtText(
    WidgetTester tester,
    TextEditingController controller,
    String text,
  ) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
  }

  testWidgets('ArrowUp enters the suggestion bar and Enter selects', (
    tester,
  ) async {
    final controller = TextEditingController();
    var sends = 0;
    await pumpChatInput(tester, controller, onSend: () => sends++);

    await typeAtText(tester, controller, '@');
    expect(find.text('@alice'), findsOneWidget);
    expect(find.text('@bob'), findsOneWidget);
    expect(find.text('@alina'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    // 首次按上键进入候选栏并选中末项（最靠近输入框的一项）
    expect(controller.text, '@alina ');
    expect(sends, 0);
    expect(find.text('@alina'), findsNothing);
    controller.dispose();
  });

  testWidgets('ArrowUp / ArrowDown move the highlight inside the list', (
    tester,
  ) async {
    final controller = TextEditingController();
    await pumpChatInput(tester, controller);

    await typeAtText(tester, controller, '@');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    // alina -> bob
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    // bob -> alina
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    // alina -> bob
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(controller.text, '@bob ');
    controller.dispose();
  });

  testWidgets('ArrowDown enters the list from the first item', (tester) async {
    final controller = TextEditingController();
    await pumpChatInput(tester, controller);

    await typeAtText(tester, controller, '@');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(controller.text, '@alice ');
    controller.dispose();
  });

  testWidgets('filtered results can be entered with ArrowUp', (tester) async {
    final controller = TextEditingController();
    await pumpChatInput(tester, controller);

    await typeAtText(tester, controller, '@ali');
    expect(find.text('@alice'), findsOneWidget);
    expect(find.text('@alina'), findsOneWidget);
    expect(find.text('@bob'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(controller.text, '@alice ');
    controller.dispose();
  });

  testWidgets('Enter still sends while suggestions are open but not active', (
    tester,
  ) async {
    final controller = TextEditingController();
    var sends = 0;
    await pumpChatInput(tester, controller, onSend: () => sends++);

    await typeAtText(tester, controller, '@');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(sends, 1);
    controller.dispose();
  });

  testWidgets('Escape leaves the list and Enter then sends', (tester) async {
    final controller = TextEditingController();
    var sends = 0;
    await pumpChatInput(tester, controller, onSend: () => sends++);

    await typeAtText(tester, controller, '@');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    // 退出候选栏但列表仍保留
    expect(find.text('@alice'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(sends, 1);
    expect(controller.text, '@');
    controller.dispose();
  });

  testWidgets('typing while active re-filters and highlights the first match', (
    tester,
  ) async {
    final controller = TextEditingController();
    await pumpChatInput(tester, controller);

    await typeAtText(tester, controller, '@');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await typeAtText(tester, controller, '@a');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(controller.text, '@alice ');
    controller.dispose();
  });

  testWidgets('Tab also confirms the active suggestion', (tester) async {
    final controller = TextEditingController();
    await pumpChatInput(tester, controller);

    await typeAtText(tester, controller, '@');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    expect(controller.text, '@alina ');
    controller.dispose();
  });

  testWidgets('Shift+ArrowUp does not enter the suggestion bar', (
    tester,
  ) async {
    final controller = TextEditingController();
    var sends = 0;
    await pumpChatInput(tester, controller, onSend: () => sends++);

    await typeAtText(tester, controller, '@');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(sends, 1);
    controller.dispose();
  });

  testWidgets('tapping a suggestion still inserts the mention', (tester) async {
    final controller = TextEditingController();
    await pumpChatInput(tester, controller);

    await typeAtText(tester, controller, '@');
    await tester.tap(find.text('@bob'));
    await tester.pump();

    expect(controller.text, '@bob ');
    controller.dispose();
  });

  testWidgets('mention keyboard navigation works without a host focus node', (
    tester,
  ) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MentionTextField(controller: controller, mentionUsers: _users),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '@');
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(controller.text, '@alina ');
    controller.dispose();
  });
}
