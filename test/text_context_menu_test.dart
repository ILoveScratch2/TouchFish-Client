import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchfish_client/l10n/app_localizations.dart';
import 'package:touchfish_client/widgets/app_context_menu.dart';
import 'package:touchfish_client/widgets/markdown_renderer.dart';

const _localizationsDelegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

Widget _desktopApp(Widget home) => MaterialApp(
  theme: ThemeData(platform: TargetPlatform.windows),
  locale: const Locale('en'),
  localizationsDelegates: _localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: home),
);

void main() {
  testWidgets('desktop right click on selectable markdown uses app menu', (
    tester,
  ) async {
    await tester.pumpWidget(
      _desktopApp(
        const MarkdownRenderer(data: 'forum body text', selectable: true),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.text('forum body text'),
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();

    expect(find.byType(AdaptiveTextSelectionToolbar), findsNothing);
    expect(find.byType(PopupMenuItem<AppContextMenuItem>), findsWidgets);
  });

  testWidgets('desktop right click on selectable text uses app menu', (
    tester,
  ) async {
    await tester.pumpWidget(
      _desktopApp(
        const SelectableText(
          'plain selectable text',
          contextMenuBuilder: buildAppSelectableTextContextMenu,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.text('plain selectable text'),
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();

    expect(find.byType(AdaptiveTextSelectionToolbar), findsNothing);
    expect(find.byType(PopupMenuItem<AppContextMenuItem>), findsWidgets);
  });
}
