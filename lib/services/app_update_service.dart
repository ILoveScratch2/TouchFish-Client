import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_app_update/flutter_app_update.dart';
import 'package:flutter_app_update/result_model.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/talker.dart';
import 'android_abi_probe.dart';

/// 更新包的投递方式
enum UpdateDelivery {
  /// 下载后静默运行安装器（Windows）
  installer,

  /// 下载后打开磁盘映像（macOS）
  diskImage,

  /// 下载压缩包后替换 AppImage（Linux）
  appImage,

  /// 原生下载/安装器（Android）
  apk,

  /// 不在应用内下载，交给浏览器 / 包管理器
  external,
}

/// 运行环境归类
enum UpdateHost { windows, macOS, linux, android, other }

/// Android 打包所用 ABI
enum AndroidAbi {
  arm64V8('arm64-v8a'),
  armeabiV7a('armeabi-v7a'),
  x86_64('x86_64');

  const AndroidAbi(this.abiName);

  final String abiName;

  String get apkFileName => 'touchfish-android-$abiName.apk';
}

@immutable
class UpdateTarget {
  const UpdateTarget({
    required this.delivery,
    required this.pageUrl,
    this.downloadUrl,
  });

  final UpdateDelivery delivery;

  final String? downloadUrl;

  final Uri pageUrl;

  bool get needsDownload => delivery != UpdateDelivery.external;
}

class VersionCheckResult {
  final bool hasUpdate;
  final String? remoteVersion;
  final String? currentVersion;
  final String? error;

  /// 最新版本的变动说明
  final String changelog;

  /// 本次强制触发
  final bool forced;

  const VersionCheckResult({
    required this.hasUpdate,
    this.remoteVersion,
    this.currentVersion,
    this.error,
    this.changelog = '',
    this.forced = false,
  });
}

@immutable
class LatestReleaseFeed {
  const LatestReleaseFeed({required this.version, this.changelog = ''});

  final String version;
  final String changelog;
}

/// Windows 静默安装器启动器
/// Test
typedef WindowsInstallerRunner =
    Future<ProcessResult> Function(
      String executablePath,
      List<String> arguments,
    );

Future<ProcessResult> _runInstallerProcess(
  String executablePath,
  List<String> arguments,
) => Process.run(executablePath, arguments);

int compareVersions(String a, String b) {
  final aParts = a
      .split('+')
      .first
      .trim()
      .split('.')
      .map((p) => int.tryParse(p.trim()) ?? 0)
      .toList();
  final bParts = b
      .split('+')
      .first
      .trim()
      .split('.')
      .map((p) => int.tryParse(p.trim()) ?? 0)
      .toList();
  final length = aParts.length > bParts.length ? aParts.length : bParts.length;
  for (var i = 0; i < length; i++) {
    final aPart = i < aParts.length ? aParts[i] : 0;
    final bPart = i < bParts.length ? bParts[i] : 0;
    if (aPart != bPart) return aPart.compareTo(bPart);
  }
  return 0;
}

class AppUpdateService {
  AppUpdateService._();
  static final AppUpdateService instance = AppUpdateService._();

  /// 最新版本清单：Markdown
  /// 首行是版本号，其后是该版本的更新日志
  static const String latestVersionUrl =
      'https://touchfish.xin/updates/tfc/latest';

  static const String changelogUrl = 'https://touchfish.xin/updates/tfc/log';
  static const String downloadBaseUrl =
      'https://v4.gh-proxy.com/https://github.com/ILoveScratch2/TouchFish-Client/releases/download';
  static const String releasePageBaseUrl =
      'https://github.com/ILoveScratch2/TouchFish-Client/releases';

  static const String _installerPrefix = 'touchfish-installer-';
  static const String _macPrefix = 'touchfish-macos-';
  static const String _linuxPrefix = 'touchfish-linux-';
  static const String _apkPrefix = 'touchfish-update-';

  static final RegExp _versionToken = RegExp(
    r'v?([0-9]+(?:\.[0-9]+){0,3}(?:-[A-Za-z0-9._-]+)?)',
    caseSensitive: false,
  );

  /// 测试注入点
  @visibleForTesting
  http.Client? httpClientOverride;

  /// 测试注入点
  @visibleForTesting
  String? currentVersionOverride;

  /// 测试注入点
  @visibleForTesting
  Future<Directory> Function()? temporaryDirectoryOverride;

  /// 默认客户端延迟创建
  http.Client? _defaultClient;

  http.Client get _client =>
      httpClientOverride ?? (_defaultClient ??= http.Client());

  Future<Directory> _tempDirectory() async {
    final override = temporaryDirectoryOverride;
    return override != null ? override() : getTemporaryDirectory();
  }

  bool _checked = false;
  VersionCheckResult? _lastResult;

  bool get hasChecked => _checked;

  /// 最近一次检查结果
  VersionCheckResult? get lastResult => _lastResult;

  /// 读取本机版本号
  Future<String?> currentVersion() async {
    final override = currentVersionOverride;
    if (override != null) return override;
    try {
      final info = await PackageInfo.fromPlatform();
      return info.version;
    } catch (error) {
      talker.warning('Failed to read local app version: $error');
      return null;
    }
  }

  /// 拉取并解析
  Future<LatestReleaseFeed?> fetchLatestFeed() async {
    if (kIsWeb) return null;
    try {
      final response = await _client
          .get(
            Uri.parse(latestVersionUrl),
            headers: const {
              // 版本号是强时效数据
              'Cache-Control': 'no-cache',
              'Pragma': 'no-cache',
            },
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        talker.warning(
          'Latest version fetch failed: HTTP ${response.statusCode}',
        );
        return null;
      }
      final feed = parseLatestFeed(
        utf8.decode(response.bodyBytes, allowMalformed: true),
      );
      if (feed == null) {
        talker.warning('Latest version fetch failed: unparsable payload');
      }
      return feed;
    } catch (error, stackTrace) {
      talker.warning('Latest version fetch failed: $error', error, stackTrace);
      return null;
    }
  }

  /// 检查是否有新版本
  Future<VersionCheckResult> checkForUpdate({bool force = false}) async {
    if (kIsWeb) {
      return const VersionCheckResult(hasUpdate: false);
    }

    final current = await currentVersion();
    final feed = await fetchLatestFeed();

    if (feed == null) {
      final failed = VersionCheckResult(
        hasUpdate: force,
        currentVersion: current,
        remoteVersion: force ? current : null,
        error: 'Latest version unavailable',
        forced: force,
      );
      _checked = true;
      _lastResult = failed;
      return failed;
    }

    final remote = feed.version;
    final isDevBuild = remote.toLowerCase().contains('dev-build');
    final isNewer = current != null && compareVersions(remote, current) > 0;
    // dev-build
    final hasUpdate = force || (!isDevBuild && current != null && isNewer);

    final result = VersionCheckResult(
      hasUpdate: hasUpdate,
      remoteVersion: remote,
      currentVersion: current,
      changelog: feed.changelog,
      forced: force,
    );
    _checked = true;
    _lastResult = result;
    return result;
  }

  /// 强制走一遍更新
  Future<VersionCheckResult> forceUpdateCheck() => checkForUpdate(force: true);

  /// 解析 latest
  @visibleForTesting
  static LatestReleaseFeed? parseLatestFeed(String body) {
    final normalized = body
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll('\uFEFF', '');
    final trimmedBody = normalized.trim();
    if (trimmedBody.isEmpty || trimmedBody.startsWith('<')) return null;

    final match = _versionToken.firstMatch(trimmedBody);
    if (match == null) return null;

    return LatestReleaseFeed(
      version: match.group(1)!.trim(),
      changelog: _changelogAfterVersion(trimmedBody.substring(match.end)),
    );
  }

  /// 截取版本号之后的正文
  static String _changelogAfterVersion(String rest) {
    final newlineIndex = rest.indexOf('\n');
    final firstLine = newlineIndex < 0 ? rest : rest.substring(0, newlineIndex);
    final tail = newlineIndex < 0 ? '' : rest.substring(newlineIndex);
    final head = firstLine
        .trim()
        .replaceFirst(RegExp(r'^[-–—:：|]+'), '')
        .trim();
    if (head.isEmpty) return tail.trim();
    return '$head$tail'.trim();
  }

  /// 仅取版本号
  @visibleForTesting
  static String? parseLatestVersion(String body) =>
      parseLatestFeed(body)?.version;

  /// 拉取完整更新日志
  Future<String?> fetchChangelog() async {
    try {
      final response = await _client
          .get(Uri.parse(changelogUrl))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        talker.warning('Changelog fetch failed: HTTP ${response.statusCode}');
        return null;
      }
      return utf8.decode(response.bodyBytes, allowMalformed: true);
    } catch (error, stackTrace) {
      talker.error('Changelog fetch failed', error, stackTrace);
      return null;
    }
  }

  /// 发布页
  static String releasePageUrlFor(String version) =>
      '$releasePageBaseUrl/tag/${Uri.encodeComponent(version)}';

  static UpdateHost get currentHost {
    if (kIsWeb) return UpdateHost.other;
    if (Platform.isWindows) return UpdateHost.windows;
    if (Platform.isMacOS) return UpdateHost.macOS;
    if (Platform.isLinux) return UpdateHost.linux;
    if (Platform.isAndroid) return UpdateHost.android;
    return UpdateHost.other;
  }

  /// 测试注入点
  @visibleForTesting
  AndroidAbi? androidAbiOverride;

  /// 解析本机 Android ABI
  ///
  /// 优先读系统的 `SUPPORTED_ABIS`
  Future<AndroidAbi> resolveAndroidAbi() async {
    final override = androidAbiOverride;
    if (override != null) return override;
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      final resolved = pickAndroidAbi(info.supportedAbis);
      if (resolved != null) return resolved;
    } catch (error) {
      talker.warning('Failed to read Android ABIs: $error');
    }
    return androidAbiFromProcess();
  }

  /// 按系统给的优先顺序挑第一个有产物的 ABI（arm64-v8a 优先于 armeabi-v7a
  @visibleForTesting
  static AndroidAbi? pickAndroidAbi(List<String> supportedAbis) {
    for (final raw in supportedAbis) {
      switch (raw.toLowerCase().trim()) {
        case 'arm64-v8a':
          return AndroidAbi.arm64V8;
        case 'armeabi-v7a':
        case 'armeabi':
          return AndroidAbi.armeabiV7a;
        case 'x86_64':
          return AndroidAbi.x86_64;
      }
    }
    return null;
  }

  /// 当前进程的 ABI
  @visibleForTesting
  static AndroidAbi androidAbiFromProcess() {
    return pickAndroidAbi(<String>[currentProcessAndroidAbi()]) ??
        AndroidAbi.arm64V8;
  }

  /// 解析某版本在当前平台的更新产物
  static Future<UpdateTarget> resolveUpdateTarget(String version) async {
    final host = currentHost;
    final abi = host == UpdateHost.android
        ? await AppUpdateService.instance.resolveAndroidAbi()
        : null;
    return resolveUpdateTargetFor(version, host, androidAbi: abi);
  }

  /// 可注入平台的解析实现
  @visibleForTesting
  static UpdateTarget resolveUpdateTargetFor(
    String version,
    UpdateHost host, {
    AndroidAbi? androidAbi,
  }) {
    final pageUrl = Uri.parse(releasePageUrlFor(version));
    final encodedVersion = Uri.encodeComponent(version);
    String direct(String fileName) =>
        '$downloadBaseUrl/$encodedVersion/$fileName';

    switch (host) {
      case UpdateHost.android:
        final abi = androidAbi ?? AndroidAbi.arm64V8;
        return UpdateTarget(
          delivery: UpdateDelivery.apk,
          downloadUrl: direct(abi.apkFileName),
          pageUrl: pageUrl,
        );
      case UpdateHost.windows:
        return UpdateTarget(
          delivery: UpdateDelivery.installer,
          downloadUrl: direct('windows-x86_64-setup.exe'),
          pageUrl: pageUrl,
        );
      case UpdateHost.macOS:
        // CI 会把 DMG 重命名为固定名
        return UpdateTarget(
          delivery: UpdateDelivery.diskImage,
          downloadUrl: direct('touchfish-macos.dmg'),
          pageUrl: pageUrl,
        );
      case UpdateHost.linux:
        // CI 产出的 AppImage 压缩包
        return UpdateTarget(
          delivery: UpdateDelivery.appImage,
          downloadUrl: direct('touchfish-linux-x86_64.AppImage.zip'),
          pageUrl: pageUrl,
        );
      case UpdateHost.other:
        return UpdateTarget(
          delivery: UpdateDelivery.external,
          pageUrl: pageUrl,
        );
    }
  }

  /// 更新下载产物在临时目录中的文件名
  @visibleForTesting
  static String tempFileNameFor(String downloadUrl, {DateTime? now}) {
    final urlPath = Uri.tryParse(downloadUrl)?.path ?? downloadUrl;
    final sourceName = urlPath.split('/').last;
    final dot = sourceName.lastIndexOf('.');
    final extension = dot > 0 ? sourceName.substring(dot).toLowerCase() : '';
    final prefix = switch (extension) {
      '.dmg' => _macPrefix,
      '.zip' => _linuxPrefix,
      '.apk' => _apkPrefix,
      _ => _installerPrefix,
    };
    final stamp = (now ?? DateTime.now()).millisecondsSinceEpoch;
    return '$prefix$stamp$extension';
  }

  /// 清理此前遗留的更新产物
  Future<int> cleanupPreviousUpdateArtifacts() async {
    try {
      final tempDir = await _tempDirectory();
      if (!await tempDir.exists()) return 0;
      var deleted = 0;
      await for (final entity in tempDir.list(followLinks: false)) {
        final name = p.basename(entity.path);
        final lower = name.toLowerCase();
        final removableFile =
            entity is File &&
            ((name.startsWith(_installerPrefix) && lower.endsWith('.exe')) ||
                (name.startsWith(_macPrefix) && lower.endsWith('.dmg')) ||
                (name.startsWith(_linuxPrefix) &&
                    (lower.endsWith('.zip') || lower.endsWith('.appimage'))) ||
                (name.startsWith(_apkPrefix) && lower.endsWith('.apk')));
        final removableDirectory =
            entity is Directory &&
            (name.startsWith(_linuxPrefix) ||
                name.startsWith(_installerPrefix));
        if (!removableFile && !removableDirectory) continue;
        try {
          await entity.delete(recursive: entity is Directory);
          deleted++;
        } catch (error) {
          talker.warning('Failed to clean update artifact $name: $error');
        }
      }
      return deleted;
    } catch (error) {
      talker.warning('Failed to clean previous update artifacts: $error');
      return 0;
    }
  }

  /// 流式下载更新文件到临时目录
  Future<String?> downloadUpdate(
    String downloadUrl, {
    void Function(int received, int total)? onProgress,
  }) async {
    final uri = Uri.tryParse(downloadUrl);
    if (uri == null) return null;

    final tempDir = await _tempDirectory();
    final fileName = tempFileNameFor(downloadUrl);
    final tempFile = File(p.join(tempDir.path, fileName));
    IOSink? sink;

    try {
      await cleanupPreviousUpdateArtifacts();
      await tempDir.create(recursive: true);

      final request = http.Request('GET', uri);
      final response = await _client
          .send(request)
          .timeout(const Duration(seconds: 30));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        talker.warning('Update download failed: HTTP ${response.statusCode}');
        return null;
      }

      final total = response.contentLength ?? -1;
      sink = tempFile.openWrite();
      var received = 0;
      await for (final chunk in response.stream.timeout(
        const Duration(seconds: 60),
      )) {
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(received, total);
      }
      await sink.flush();
      await sink.close();
      sink = null;
      onProgress?.call(received, total > 0 ? total : received);
      return tempFile.path;
    } catch (error, stackTrace) {
      talker.error('Update download failed', error, stackTrace);
      try {
        await sink?.close();
      } catch (_) {}
      await _deleteFile(tempFile.path);
      return null;
    }
  }

  /// 删除不再需要的更新文件
  Future<void> discardUpdateArtifact(String? filePath) => _deleteFile(filePath);

  static Future<void> _deleteFile(String? filePath) async {
    if (filePath == null || filePath.isEmpty) return;
    try {
      final file = File(filePath);
      if (await file.exists()) await file.delete();
    } catch (error) {
      talker.warning('Failed to delete update file $filePath: $error');
    }
  }

  /// Windows 静默安装器参数
  static const List<String> windowsInstallArguments = <String>[
    '/SP-',
    '/SILENT',
    '/SUPPRESSMSGBOXES',
    '/NORESTART',
    '/CLOSEAPPLICATIONS',
    '/LOG',
  ];

  /// 运行已下载的 Windows 安装器
  Future<bool> runWindowsInstaller(
    String executablePath, {
    WindowsInstallerRunner? runner,
  }) async {
    try {
      final result = await (runner ?? _runInstallerProcess)(
        executablePath,
        windowsInstallArguments,
      );
      return result.exitCode == 0;
    } catch (error, stackTrace) {
      talker.error('Failed to launch Windows installer', error, stackTrace);
      return false;
    }
  }

  /// 从 Linux AppImage 压缩包中安全解压
  @visibleForTesting
  static Future<String?> extractAppImageFromZip(
    String zipPath,
    Directory destination,
  ) async {
    final archive = ZipDecoder().decodeBytes(await File(zipPath).readAsBytes());
    final root = p.canonicalize(destination.path);
    String? appImage;
    for (final entry in archive) {
      final rawName = entry.name.replaceAll('\\', '/');
      final relative = rawName.startsWith('/') ? rawName.substring(1) : rawName;
      if (relative.isEmpty) continue;
      final target = p.canonicalize(p.join(destination.path, relative));
      if (target != root && !p.isWithin(root, target)) {
        talker.warning('Skipping unsafe archive entry: ${entry.name}');
        continue;
      }
      if (entry.isFile) {
        final file = File(target);
        await file.parent.create(recursive: true);
        await file.writeAsBytes(entry.content as List<int>, flush: true);
        if (target.toLowerCase().endsWith('.appimage')) appImage = target;
      } else {
        await Directory(target).create(recursive: true);
      }
    }
    return appImage;
  }

  /// 安装 Linux AppImage
  Future<String?> installLinuxAppImage(
    String zipPath, {
    Directory? homeOverride,
  }) async {
    Directory? extractDir;
    try {
      final tempDir = await _tempDirectory();
      final stamp = DateTime.now().millisecondsSinceEpoch;
      extractDir = Directory(
        p.join(tempDir.path, '${_linuxPrefix}extract-$stamp'),
      );
      await extractDir.create(recursive: true);

      final appImage = await extractAppImageFromZip(zipPath, extractDir);
      if (appImage == null) {
        talker.warning('Linux update archive contains no AppImage');
        return null;
      }

      final homePath = homeOverride?.path ?? Platform.environment['HOME'];
      if (homePath == null || homePath.isEmpty) return null;
      final destinationDir = Directory(p.join(homePath, '.local', 'bin'));
      await destinationDir.create(recursive: true);
      final destinationPath = p.join(
        destinationDir.path,
        'touchfish-client.AppImage',
      );
      final stagingFile = File('$destinationPath.new');
      await File(appImage).copy(stagingFile.path);
      final chmod = await Process.run('chmod', <String>[
        '+x',
        stagingFile.path,
      ]);
      if (chmod.exitCode != 0) {
        talker.warning('Failed to chmod AppImage: ${chmod.stderr}');
        await _deleteFile(stagingFile.path);
        return null;
      }
      await stagingFile.rename(destinationPath);
      return destinationPath;
    } catch (error, stackTrace) {
      talker.error('Linux update installation failed', error, stackTrace);
      return null;
    } finally {
      try {
        if (extractDir != null && await extractDir.exists()) {
          await extractDir.delete(recursive: true);
        }
      } catch (_) {}
    }
  }

  /// Android 原生下载系统安装器
  Future<void> installAndroidUpdate(
    String url, {
    required String apkName,
  }) async {
    if (!Platform.isAndroid) return;
    AzhonAppUpdate.dispose();
    AzhonAppUpdate.listener((ResultModel result) {
      if (result.type == ResultType.done) {
        final apkPath = result.apk;
        unawaited(
          Future<void>.delayed(const Duration(seconds: 10), () async {
            await _deleteFile(apkPath);
          }),
        );
      } else if (result.type == ResultType.error) {
        talker.warning(
          'Android update download failed: ${result.exception ?? 'unknown'}',
        );
      }
    });
    try {
      await AzhonAppUpdate.update(
        UpdateModel(url, apkName, 'ic_launcher', releasePageBaseUrl),
      );
    } catch (error, stackTrace) {
      AzhonAppUpdate.dispose();
      talker.error('Android update failed to start', error, stackTrace);
      rethrow;
    }
  }

  Future<void> revealFile(String filePath) async {
    try {
      final opened = await launchUrl(Uri.file(filePath));
      if (!opened) {
        talker.warning('Failed to open update file at $filePath');
      }
    } catch (error, stackTrace) {
      talker.error('Failed to reveal update file', error, stackTrace);
    }
  }
}
