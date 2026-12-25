import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchfish_client/services/app_foreground_service.dart';
import 'package:touchfish_client/widgets/foreground_ticker_mode.dart';

void main() {
  testWidgets('ForegroundTickerMode pauses tickers when app is not foreground', (
    tester,
  ) async {
    final service = AppForegroundService.instance;
    service.setWindowVisible(true);
    addTearDown(() => service.setWindowVisible(true));

    bool? tickerEnabled;
    await tester.pumpWidget(
      ForegroundTickerMode(
        child: Builder(
          builder: (context) {
            tickerEnabled = TickerMode.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(tickerEnabled, isTrue);

    service.setWindowVisible(false);
    await tester.pump();
    expect(tickerEnabled, isFalse);

    service.setWindowVisible(true);
    await tester.pump();
    expect(tickerEnabled, isTrue);
  });
}
