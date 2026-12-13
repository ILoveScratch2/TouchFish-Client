import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchfish_client/l10n/app_localizations.dart';
import 'package:touchfish_client/utils/call_presentation.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('zh'));
  });

  test('a camera the system silently replaced explains why', () {
    final text = callCameraSwitchFailureText(
      l10n,
      StateError(
        'Camera "cam-2" is unavailable (the system fell back to "cam-1")',
      ),
    );
    expect(text, l10n.callCameraBusy);
  });

  test('a camera that opens but never produces frames is reported too', () {
    final text = callCameraSwitchFailureText(
      l10n,
      StateError('Camera "cam-2" produced no frames'),
    );
    expect(text, l10n.callCameraBusy);
  });

  test('other failures keep the generic message', () {
    final text = callCameraSwitchFailureText(l10n, Exception('boom'));
    expect(text, l10n.callCameraSwitchFailed);
  });
}
