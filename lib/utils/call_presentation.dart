import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

import '../l10n/app_localizations.dart';
import '../models/settings_service.dart';

/// 是否允许在桌面端用浮动面板呈现通话
bool get isDesktopCallHost =>
    !kIsWeb &&
    (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

/// 桌面端当前浮动面板
bool get useFloatingCallPanel =>
    isDesktopCallHost &&
    !SettingsService.instance.getValue<bool>('callUseFullScreen', false);

String callCameraSwitchFailureText(AppLocalizations l10n, Object error) {
  final message = error is StateError ? error.message : error.toString();
  if (message.contains('no video channel')) return l10n.callCameraNoChannel;
  if (message.contains('unavailable') ||
      message.contains('no frames') ||
      message.contains('no video track')) {
    return l10n.callCameraBusy;
  }
  return l10n.callCameraSwitchFailed;
}
