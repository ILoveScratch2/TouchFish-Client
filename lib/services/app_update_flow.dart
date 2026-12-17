import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../utils/talker.dart';
import '../widgets/app_alert_dialog.dart';
import '../widgets/changelog_view.dart';
import 'app_update_service.dart';

class _UpdateProgress {
  const _UpdateProgress({required this.fraction, required this.message});

  final double? fraction;
  final String message;
}

class AppUpdateFlow {
  AppUpdateFlow._();
  static final AppUpdateFlow instance = AppUpdateFlow._();

  bool _running = false;

  /// 只做一次静默检查
  Future<VersionCheckResult?> checkQuietly() async {
    try {
      return await AppUpdateService.instance.checkForUpdate();
    } catch (error, stackTrace) {
      talker.error('Manual update check failed', error, stackTrace);
      return null;
    }
  }

  /// 把检查结果反馈给用户
  Future<void> presentResult(
    BuildContext context,
    VersionCheckResult result,
  ) async {
    if (!context.mounted) return;

    if (result.hasUpdate) {
      await promptIfNeeded(
        context,
        remoteVersion: result.remoteVersion,
        currentVersion: result.currentVersion,
        changelog: result.changelog,
      );
      return;
    }

    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.error != null
              ? (l10n?.aboutUpdateCheckFailed ?? 'Cannot reach update server')
              : (l10n?.aboutUpdateUpToDate ?? 'Already up to date'),
        ),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom + 16,
          left: 16,
          right: 16,
        ),
      ),
    );
  }

  /// 检查一次结果反馈
  Future<VersionCheckResult?> checkManually(BuildContext context) async {
    if (!context.mounted) return null;
    final result = await checkQuietly();
    if (result == null || !context.mounted) return result;
    await presentResult(context, result);
    return result;
  }

  /// 展示更新提示
  Future<void> promptIfNeeded(
    BuildContext context, {
    required String? remoteVersion,
    required String? currentVersion,
    String changelog = '',
    bool force = false,
  }) async {
    if (_running || !context.mounted) return;
    // 非强制场景下必须知道远端版本
    if (!force && remoteVersion == null) return;
    _running = true;
    try {
      final l10n = AppLocalizations.of(context);
      final targetVersion = remoteVersion ?? currentVersion ?? '';

      // latest 没有内嵌正文时
      var markdown = changelog.trim();
      if (markdown.isEmpty) {
        try {
          markdown =
              (await AppUpdateService.instance.fetchChangelog())?.trim() ?? '';
        } catch (_) {
          markdown = '';
        }
        if (!context.mounted) return;
      }

      final message =
          l10n?.updateAvailableMessage(currentVersion ?? '', targetVersion) ??
          'Current: $currentVersion\nLatest: $targetVersion';

      final shouldUpdate = await showTouchFishInfoDialog<bool>(
        context,
        title: l10n?.updateAvailableTitle,
        icon: Icons.system_update_alt_rounded,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            if (markdown.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 8),
              Text(
                l10n?.updateChangelogTitle ?? 'Changelog',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ChangelogView(
                markdown: markdown,
                maxHeight: changelogBoxHeight(context),
              ),
            ],
          ],
        ),
        actions: [
          TouchFishDialogAction<bool>(
            label: l10n?.updateLater ?? 'Later',
            result: false,
          ),
          TouchFishDialogAction<bool>(
            label: l10n?.updateNow ?? 'Update now',
            result: true,
            isPrimary: true,
          ),
        ],
      );

      if (shouldUpdate == true && context.mounted) {
        await _performUpdateFlow(context, targetVersion);
      }
    } finally {
      _running = false;
    }
  }

  /// 强制完整更新流程
  Future<void> forceUpdateFlow(BuildContext context, {String? version}) async {
    if (!context.mounted) return;
    final service = AppUpdateService.instance;
    final result = await service.forceUpdateCheck();
    if (!context.mounted) return;
    final target =
        version ?? result.remoteVersion ?? await service.currentVersion();
    if (target == null || !context.mounted) return;
    await promptIfNeeded(
      context,
      remoteVersion: target,
      currentVersion: result.currentVersion,
      changelog: result.changelog,
      force: true,
    );
  }

  Future<void> _performUpdateFlow(
    BuildContext context,
    String remoteVersion,
  ) async {
    if (remoteVersion.isEmpty) return;
    final target = await AppUpdateService.resolveUpdateTarget(remoteVersion);
    if (!context.mounted) return;

    switch (target.delivery) {
      case UpdateDelivery.installer:
        await _performWindowsUpdate(context, target.downloadUrl!);
      case UpdateDelivery.diskImage:
        await _performMacUpdate(context, target.downloadUrl!);
      case UpdateDelivery.appImage:
        await _performLinuxUpdate(context, target.downloadUrl!);
      case UpdateDelivery.apk:
        await _performAndroidUpdateFlow(context, target, remoteVersion);
      case UpdateDelivery.external:
        await _openExternalUpdatePage(context, target);
    }
  }

  ValueNotifier<_UpdateProgress> _newProgress(AppLocalizations? l10n) {
    return ValueNotifier<_UpdateProgress>(
      _UpdateProgress(
        fraction: null,
        message: l10n?.updateDownloading ?? 'Downloading update...',
      ),
    );
  }

  void _updateDownloadProgress(
    ValueNotifier<_UpdateProgress> progress,
    int received,
    int total,
  ) {
    final fraction = total > 0
        ? (received / total).clamp(0.0, 1.0).toDouble()
        : null;
    progress.value = _UpdateProgress(
      fraction: fraction,
      message: progress.value.message,
    );
  }

  /// 显示不可取消的进度弹窗
  Future<void> _runWithProgressDialog(
    BuildContext context, {
    required ValueNotifier<_UpdateProgress> progress,
    required Future<void> Function() task,
  }) async {
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final dialogFuture = showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _UpdateProgressDialog(progress: progress),
    );
    try {
      await task();
    } finally {
      if (rootNavigator.mounted) rootNavigator.pop();
      await dialogFuture;
    }
  }

  Future<void> _showDownloadFailedDialog(
    BuildContext context,
    AppLocalizations? l10n,
  ) {
    return showTouchFishErrorDialog<void>(
      context,
      title: l10n?.updateDownloadFailedTitle,
      message:
          l10n?.updateDownloadFailedMessage ??
          'Update download failed. Please check your network and try again.',
    );
  }

  Future<void> _showInstallFailedDialog(
    BuildContext context,
    AppLocalizations? l10n,
  ) {
    return showTouchFishErrorDialog<void>(
      context,
      title: l10n?.updateInstallFailedTitle ?? 'Install failed',
      message:
          l10n?.updateInstallFailedMessage ??
          'The update could not be installed. Please download and install it '
              'again from the release page.',
    );
  }

  /// Windows
  /// 流式下载安装器后静默运行
  /// 安装完成后由 Setup 以原用户权限
  Future<void> _performWindowsUpdate(
    BuildContext context,
    String downloadUrl,
  ) async {
    final service = AppUpdateService.instance;
    final l10n = AppLocalizations.of(context);
    final progress = _newProgress(l10n);
    String? path;
    var installed = false;

    await _runWithProgressDialog(
      context,
      progress: progress,
      task: () async {
        path = await service.downloadUpdate(
          downloadUrl,
          onProgress: (received, total) =>
              _updateDownloadProgress(progress, received, total),
        );
        if (path == null) return;
        progress.value = _UpdateProgress(
          fraction: null,
          message: l10n?.updateInstalling ?? 'Installing update...',
        );
        installed = await service.runWindowsInstaller(path!);
      },
    );
    if (!context.mounted) return;

    if (path == null) {
      await _showDownloadFailedDialog(context, l10n);
      return;
    }
    if (!installed) {
      await service.discardUpdateArtifact(path);
      if (!context.mounted) return;
      await _showInstallFailedDialog(context, l10n);
      return;
    }
    exit(0);
  }

  /// macOS
  /// 下载 DMG 后挂载
  Future<void> _performMacUpdate(
    BuildContext context,
    String downloadUrl,
  ) async {
    final service = AppUpdateService.instance;
    final l10n = AppLocalizations.of(context);
    final progress = _newProgress(l10n);
    String? path;

    await _runWithProgressDialog(
      context,
      progress: progress,
      task: () async {
        path = await service.downloadUpdate(
          downloadUrl,
          onProgress: (received, total) =>
              _updateDownloadProgress(progress, received, total),
        );
      },
    );
    if (!context.mounted) return;
    if (path == null) {
      await _showDownloadFailedDialog(context, l10n);
      return;
    }

    // 打开 DMG 会挂载卷
    await service.revealFile(path!);
    if (!context.mounted) return;
    await showTouchFishInfoDialog<void>(
      context,
      title: l10n?.updateDownloadedTitle,
      message:
          l10n?.updateDmgHint ??
          'The disk image is mounted. Drag the app into Applications '
              'to finish updating.',
      actions: [TouchFishDialogAction(label: l10n?.commonOk ?? 'OK')],
    );
    exit(0);
  }

  /// Linux
  /// 下载 AppImage，解压并原子替换
  Future<void> _performLinuxUpdate(
    BuildContext context,
    String downloadUrl,
  ) async {
    final service = AppUpdateService.instance;
    final l10n = AppLocalizations.of(context);
    final progress = _newProgress(l10n);
    String? path;
    String? installedPath;

    await _runWithProgressDialog(
      context,
      progress: progress,
      task: () async {
        path = await service.downloadUpdate(
          downloadUrl,
          onProgress: (received, total) =>
              _updateDownloadProgress(progress, received, total),
        );
        if (path == null) return;
        progress.value = _UpdateProgress(
          fraction: null,
          message: l10n?.updateInstalling ?? 'Installing update...',
        );
        installedPath = await service.installLinuxAppImage(path!);
      },
    );
    await service.discardUpdateArtifact(path);
    if (!context.mounted) return;

    if (path == null) {
      await _showDownloadFailedDialog(context, l10n);
      return;
    }
    final targetPath = installedPath;
    if (targetPath == null) {
      await _showInstallFailedDialog(context, l10n);
      return;
    }
    await showTouchFishInfoDialog<void>(
      context,
      title: l10n?.updateLinuxInstalledTitle ?? 'Update installed',
      message:
          l10n?.updateLinuxInstalledMessage(targetPath) ??
          'The new version has been installed to:\n$targetPath\n'
              'Please restart the app to use it.',
      actions: [TouchFishDialogAction(label: l10n?.commonOk ?? 'OK')],
    );
  }

  Future<void> _openExternalUpdatePage(
    BuildContext context,
    UpdateTarget target,
  ) async {
    final l10n = AppLocalizations.of(context);
    final pageUrl = target.pageUrl.toString();
    final confirmed = await showTouchFishInfoDialog<bool>(
      context,
      title: l10n?.updateManualTitle ?? 'Get the update manually',
      message:
          l10n?.updateManualMessage(pageUrl) ??
          'This platform is managed by its package manager, so the app will '
              'not replace its own files.\n\nPlease download the new version '
              'from:\n$pageUrl',
      actions: [
        TouchFishDialogAction(
          label: l10n?.updateLater ?? 'Later',
          result: false,
        ),
        TouchFishDialogAction(
          label: l10n?.updateOpenReleasePage ?? 'Open release page',
          result: true,
          isPrimary: true,
        ),
      ],
    );
    if (confirmed != true) return;

    try {
      final opened = await launchUrl(
        target.pageUrl,
        mode: LaunchMode.externalApplication,
      );
      if (!opened) {
        talker.warning('Failed to open release page at $pageUrl');
      }
    } catch (error, stackTrace) {
      talker.error('Failed to open release page', error, stackTrace);
    }
  }

  String _androidApkName(String version) {
    final safe = version.replaceAll(RegExp(r'[^A-Za-z0-9._+-]'), '_');
    return safe.isEmpty ? 'touchfish-update.apk' : 'touchfish-update-$safe.apk';
  }

  /// Android
  /// 原生 flutter_app_update 下载并唤起系统安装器
  Future<void> _performAndroidUpdateFlow(
    BuildContext context,
    UpdateTarget target,
    String remoteVersion,
  ) async {
    final service = AppUpdateService.instance;
    final l10n = AppLocalizations.of(context);
    try {
      await service.installAndroidUpdate(
        target.downloadUrl!,
        apkName: _androidApkName(remoteVersion),
      );
    } catch (error, stackTrace) {
      talker.error('Android update failed to start', error, stackTrace);
      if (!context.mounted) return;
      await _showInstallFailedDialog(context, l10n);
    }
  }
}

/// 下载/安装进度弹窗
class _UpdateProgressDialog extends StatelessWidget {
  const _UpdateProgressDialog({required this.progress});

  final ValueListenable<_UpdateProgress> progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return PopScope(
      canPop: false,
      child: AlertDialog(
        content: ValueListenableBuilder<_UpdateProgress>(
          valueListenable: progress,
          builder: (context, value, _) {
            final fraction = value.fraction;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        value: fraction,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: Text(value.message)),
                  ],
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(value: fraction, minHeight: 4),
                if (fraction != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${(fraction * 100).clamp(0, 100).toStringAsFixed(0)}%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
