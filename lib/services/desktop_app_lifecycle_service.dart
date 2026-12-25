import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../models/app_state.dart';
import '../models/settings_service.dart';
import '../services/app_foreground_service.dart';
import '../services/lock_service.dart';
import '../services/multi_instance_guard.dart';
import '../utils/l10n.dart';
import '../utils/talker.dart';

class DesktopAppLifecycleService with TrayListener, WindowListener {
  static final DesktopAppLifecycleService instance =
      DesktopAppLifecycleService._();

  DesktopAppLifecycleService._();

  static const String keyCloseToTray = 'closeToTray';
  static const String keyWasInTray = 'was_in_tray';
  static const String keyWindowMaximized = 'window_maximized';

  bool _initialized = false;
  bool _isQuitting = false;
  bool _trayReady = false;
  String? _lastTrayLanguage;

  bool get wasHiddenInTray => _wasHiddenInTray;
  bool _wasHiddenInTray = false;

  /// Whether closing the main window should hide to tray instead of exiting.
  bool get isCloseToTrayEnabled =>
      SettingsService.instance.getValue<bool>(keyCloseToTray, true);

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    if (kIsWeb ||
        (!Platform.isWindows && !Platform.isMacOS && !Platform.isLinux)) {
      return;
    }

    windowManager.addListener(this);
    trayManager.addListener(this);

    final prefs = await SharedPreferences.getInstance();
    _wasHiddenInTray = prefs.getBool(keyWasInTray) ?? false;

    // 语言切换后刷新托盘菜单与提示，无需重启应用。
    AppState.instance.addListener(_onAppStateChanged);
  }

  void _onAppStateChanged() {
    if (!_trayReady) return;
    final languageCode = currentAppLocalizations().localeName;
    if (languageCode == _lastTrayLanguage) return;
    _lastTrayLanguage = languageCode;
    unawaited(_applyTrayLabels());
  }

  Future<void> afterWindowReady() async {
    if (kIsWeb ||
        (!Platform.isWindows && !Platform.isMacOS && !Platform.isLinux)) {
      return;
    }
    await _setupTray();
    await windowManager.setPreventClose(true);
  }

  Future<void> restoreWindowState() async {
    if (kIsWeb ||
        (!Platform.isWindows && !Platform.isMacOS && !Platform.isLinux)) {
      return;
    }
    await _restoreMaximizedStateIfNeeded();
  }

  Future<void> _setupTray() async {
    try {
      final iconAsset = Platform.isWindows ? 'assets/icon.ico' : 'assets/logo.png';
      await trayManager.setIcon(iconAsset);
      await _applyTrayLabels();
      _trayReady = true;
    } catch (error, stackTrace) {
      talker.error('Failed to initialize system tray', error, stackTrace);
    }
  }

  /// 应用当前语言的托盘提示与菜单标签，托盘在 runApp() 之前建立，没有 BuildContext
  Future<void> _applyTrayLabels() async {
    final l10n = currentAppLocalizations();
    _lastTrayLanguage = l10n.localeName;
    await trayManager.setToolTip(l10n.trayTooltip);
    await trayManager.setContextMenu(
      Menu(
        items: [
          MenuItem(
            key: 'show',
            label: l10n.trayShowApp,
            onClick: (_) => showWindow(),
          ),
          MenuItem(
            key: 'hide',
            label: l10n.trayHideWindow,
            onClick: (_) => hideWindow(),
          ),
          MenuItem(
            key: 'lock',
            label: l10n.trayLock,
            onClick: (_) => LockService.instance.lock(),
          ),
          MenuItem.separator(),
          MenuItem(
            key: 'quit',
            label: l10n.trayQuit,
            onClick: (_) => quit(),
          ),
        ],
      ),
    );
  }

  Future<void> showWindow() async {
    try {
      await windowManager.show();
      await windowManager.focus();
      AppForegroundService.instance.setWindowVisible(true);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(keyWasInTray, false);
      _wasHiddenInTray = false;
    } catch (error, stackTrace) {
      talker.error('Failed to show window', error, stackTrace);
    }
  }

  Future<void> hideWindow() async {
    try {
      await _saveWindowState();
      await windowManager.hide();
      AppForegroundService.instance.setWindowVisible(false);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(keyWasInTray, true);
      _wasHiddenInTray = true;
    } catch (error, stackTrace) {
      talker.error('Failed to hide window', error, stackTrace);
    }
  }

  Future<void> quit() async {
    if (_isQuitting) return;
    _isQuitting = true;
    await _saveWindowStateBestEffort();
    await _finishFastQuit();
  }

  Future<void> _saveWindowStateBestEffort() async {
    try {
      await _saveWindowState().timeout(const Duration(milliseconds: 600));
    } catch (error, stackTrace) {
      talker.warning('Save window state during quit failed/timed out', error, stackTrace);
    }
  }

  /// 快速退出
  Future<void> _finishFastQuit() async {
    try {
      await MultiInstanceGuard.instance
          .release()
          .timeout(const Duration(milliseconds: 800));
    } catch (error, stackTrace) {
      talker.warning('Release multi-instance claim during quit failed/timed out', error, stackTrace);
    }
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(milliseconds: 500),
      );
      await prefs
          .setBool(keyWasInTray, false)
          .timeout(const Duration(milliseconds: 300));
    } catch (error, stackTrace) {
      talker.warning('Persist tray state during quit failed/timed out', error, stackTrace);
    }
    _wasHiddenInTray = false;
    try {
      await trayManager.destroy().timeout(const Duration(milliseconds: 300));
    } catch (error, stackTrace) {
      talker.warning('Destroy tray icon during quit failed/timed out', error, stackTrace);
    }
    exit(0);
  }

  // ---- WindowListener ----

  @override
  void onWindowClose() async {
    if (_isQuitting) return;

    await _saveWindowStateBestEffort();

    if (isCloseToTrayEnabled) {
      await hideWindow();
    } else {
      // Closing should still quit if close-to-tray is disabled.
      _isQuitting = true;
      _wasHiddenInTray = false;
      await _finishFastQuit();
    }
  }

  @override
  void onWindowMoved() async {
    await _saveWindowState();
  }

  @override
  void onWindowResized() async {
    await _saveWindowState();
  }

  @override
  void onWindowMaximize() async {
    await _saveWindowState();
  }

  @override
  void onWindowUnmaximize() async {
    await _saveWindowState();
  }

  Future<void> _saveWindowState() async {
    try {
      final isMinimized = await windowManager.isMinimized();
      if (isMinimized) return;
      final isMaximized = await windowManager.isMaximized();
      final bounds = await windowManager.getBounds();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('window_width', bounds.width);
      await prefs.setDouble('window_height', bounds.height);
      await prefs.setDouble('window_x', bounds.left);
      await prefs.setDouble('window_y', bounds.top);
      await prefs.setBool(keyWindowMaximized, isMaximized);
    } catch (error, stackTrace) {
      talker.error('Failed to save window state', error, stackTrace);
    }
  }

  Future<void> _restoreMaximizedStateIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final wasMaximized = prefs.getBool(keyWindowMaximized) ?? false;
    if (wasMaximized) {
      try {
        await windowManager.maximize();
      } catch (error) {
        talker.debug('Could not restore maximized window state: $error');
      }
    }
  }

  // ---- TrayListener ----

  @override
  void onTrayIconMouseDown() {
    _onTrayActivated();
  }

  @override
  void onTrayIconMouseUp() {
    _onTrayActivated();
  }

  @override
  void onTrayIconRightMouseDown() {
    // On Windows this callback fires on WM_RBUTTONUP (mouse-up), and the
    // context menu must be popped up manually because it is not shown by
    // the OS. macOS and Linux display the context menu automatically.
    // bringAppToFront=true makes TrackPopupMenu work even when the window
    // is hidden to the tray.
    if (Platform.isWindows) {
      // bringAppToFront is required so TrackPopupMenu still works while the
      // main window is hidden to the tray.
      // ignore: deprecated_member_use
      unawaited(trayManager.popUpContextMenu(bringAppToFront: true));
    }
  }

  @override
  void onTrayIconRightMouseUp() {
    // Not used on Windows (the plugin reports right-click as mouse-down).
    // macOS/Linux handle the context menu natively.
  }

  void _onTrayActivated() {
    unawaited(showWindow());
  }
}
