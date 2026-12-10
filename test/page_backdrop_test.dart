import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/models/settings_service.dart';
import 'package:touchfish_client/widgets/admin_ui.dart';
import 'package:touchfish_client/widgets/ui/page_backdrop.dart';

/// 整页叠加层
Future<void> _prepareSettings({required bool withWallpaper}) async {
  SharedPreferences.setMockInitialValues(
    withWallpaper ? {'backgroundImagePath': 'C:/tmp/wallpaper.png'} : {},
  );
  SettingsService.instance.debugReset();
  await SettingsService.instance.init();
}

Widget _host(Widget child) => MaterialApp(home: child);

int _backdropCount(WidgetTester tester) =>
    find.byType(BackdropFilter).evaluate().length;

void main() {
  testWidgets('does not add backdrop when wallpaper is disabled', (tester) async {
    await _prepareSettings(withWallpaper: false);

    await tester.pumpWidget(
      _host(const TFPageBackdrop(child: Scaffold(body: SizedBox.expand()))),
    );

    expect(_backdropCount(tester), 0);
  });

  testWidgets('adds a backdrop when wallpaper is enabled', (tester) async {
    await _prepareSettings(withWallpaper: true);

    await tester.pumpWidget(
      _host(const TFPageBackdrop(child: Scaffold(body: SizedBox.expand()))),
    );

    expect(_backdropCount(tester), 1);
  });

  testWidgets('AdminPageScaffold adds backdrop based on the backdrop parameter', (tester) async {
    await _prepareSettings(withWallpaper: true);

    await tester.pumpWidget(
      _host(const AdminPageScaffold(title: '管理', body: SizedBox.expand())),
    );
    expect(_backdropCount(tester), 0, reason: 'does not add backdrop by default for AdminPageScaffold');

    await tester.pumpWidget(
      _host(
        const AdminPageScaffold(
          title: '管理',
          backdrop: true,
          body: SizedBox.expand(),
        ),
      ),
    );
    expect(_backdropCount(tester), 1);
  });
}
