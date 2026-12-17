import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/models/settings_service.dart';
import 'package:touchfish_client/services/app_update_service.dart';
import 'package:touchfish_client/services/update_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('compareVersions', () {
    test('equal versions compare as 0', () {
      expect(compareVersions('1.2.3', '1.2.3'), 0);
      expect(compareVersions('1.2.3+4', '1.2.3'), 0);
      expect(compareVersions('1.2.3', '1.2.3+7'), 0);
    });

    test('newer versions compare positive', () {
      expect(compareVersions('1.2.4', '1.2.3'), greaterThan(0));
      expect(compareVersions('1.3.0', '1.2.9'), greaterThan(0));
      expect(compareVersions('2.0.0', '1.9.9'), greaterThan(0));
    });

    test('older versions compare negative', () {
      expect(compareVersions('1.2.3', '1.2.4'), lessThan(0));
      expect(compareVersions('1.2.9', '1.3.0'), lessThan(0));
      expect(compareVersions('1.9.9', '2.0.0'), lessThan(0));
    });

    test('handles missing components as zero', () {
      expect(compareVersions('1.2', '1.2.0'), 0);
      expect(compareVersions('1', '1.0.0'), 0);
      expect(compareVersions('1.2.1', '1.2'), greaterThan(0));
    });

    test('handles trailing build metadata', () {
      expect(compareVersions('1.2.3+100', '1.2.3+1'), 0);
      expect(compareVersions('1.2.4+1', '1.2.3+999'), greaterThan(0));
    });
  });

  group('parseLatestFeed', () {
    test('parses a bare single-line version', () {
      final feed = AppUpdateService.parseLatestFeed('1.2.3');
      expect(feed, isNotNull);
      expect(feed!.version, '1.2.3');
      expect(feed.changelog, isEmpty);
    });

    test('tolerates whitespace, BOM and line endings', () {
      expect(
        AppUpdateService.parseLatestFeed('  \uFEFF1.2.3 \r\n\r\n'),
        isA<LatestReleaseFeed>().having((f) => f.version, 'version', '1.2.3'),
      );
    });

    test('strips a v prefix', () {
      expect(AppUpdateService.parseLatestVersion('v1.2.3'), '1.2.3');
      expect(AppUpdateService.parseLatestVersion('V1.2.3'), '1.2.3');
    });

    test('accepts a pre-release suffix', () {
      expect(
        AppUpdateService.parseLatestVersion('1.2.3-dev-build'),
        '1.2.3-dev-build',
      );
      expect(AppUpdateService.parseLatestVersion('1.2.3-rc.1'), '1.2.3-rc.1');
    });

    test('keeps the markdown after the version verbatim', () {
      final feed = AppUpdateService.parseLatestFeed(
        '1.0.0\n\n> 提示段落\n\n### 标题\n\n- 新增更新区块\n- 修复关于页崩溃\n',
      );
      expect(feed!.version, '1.0.0');
      expect(feed.changelog, '> 提示段落\n\n### 标题\n\n- 新增更新区块\n- 修复关于页崩溃');
    });

    test('does not truncate long changelogs', () {
      final bullets = List.generate(200, (i) => '- 变动 $i');
      final body = ['1.0.0', ...bullets].join('\n');
      final changelog = AppUpdateService.parseLatestFeed(body)!.changelog;
      expect(changelog, bullets.join('\n'));
      expect(changelog.split('\n').length, 200);
    });

    test('keeps an inline note after the version', () {
      final feed = AppUpdateService.parseLatestFeed('1.0.0 —— 首个正式版');
      expect(feed!.version, '1.0.0');
      expect(feed.changelog, '首个正式版');
    });

    test(
      'does not eat a list marker right below the version TouchFish wyf dl tql',
      () {
        final feed = AppUpdateService.parseLatestFeed('1.0.0\n- 首个条目');
        expect(feed!.changelog, '- 首个条目');
      },
    );

    test('accepts a heading before the version', () {
      final feed = AppUpdateService.parseLatestFeed('# 0.5.0\n\n- 条目');
      expect(feed!.version, '0.5.0');
      expect(feed.changelog, '- 条目');
    });

    test('rejects HTML error pages', () {
      expect(
        AppUpdateService.parseLatestFeed(
          '<html>\n<head><title>404 Not Found</title></head>\n</html>',
        ),
        isNull,
      );
    });

    test('rejects empty bodies', () {
      expect(AppUpdateService.parseLatestFeed(''), isNull);
      expect(AppUpdateService.parseLatestFeed('   \n\n'), isNull);
    });
  });

  group('checkForUpdate', () {
    final service = AppUpdateService.instance;

    tearDown(() {
      service.httpClientOverride = null;
      service.currentVersionOverride = null;
    });

    MockClient respondWith(String body, {int status = 200}) {
      return MockClient((request) async {
        expect(request.url.toString(), AppUpdateService.latestVersionUrl);
        // 用 bytes 构造，避免 http.Response 按 latin1 编码中文时抛错。
        return http.Response.bytes(
          utf8.encode(body),
          status,
          headers: {'content-type': 'text/plain; charset=utf-8'},
        );
      });
    }

    test('reports an update when the remote version is newer', () async {
      service.currentVersionOverride = '1.0.0';
      service.httpClientOverride = respondWith('1.1.0\n- 修好了些东西');

      final result = await service.checkForUpdate();

      expect(result.hasUpdate, isTrue);
      expect(result.remoteVersion, '1.1.0');
      expect(result.currentVersion, '1.0.0');
      expect(result.changelog, '- 修好了些东西');
      expect(result.error, isNull);
    });

    test('does not report an update when versions match', () async {
      service.currentVersionOverride = '1.1.0';
      service.httpClientOverride = respondWith('v1.1.0');

      final result = await service.checkForUpdate();

      expect(result.hasUpdate, isFalse);
      expect(result.remoteVersion, '1.1.0');
    });

    test('does not report an update when the local build is newer', () async {
      service.currentVersionOverride = '2.0.0';
      service.httpClientOverride = respondWith('1.9.9');

      expect((await service.checkForUpdate()).hasUpdate, isFalse);
    });

    test('ignores dev-build markers', () async {
      service.currentVersionOverride = '1.0.0';
      service.httpClientOverride = respondWith('1.1.0-dev-build');

      expect((await service.checkForUpdate()).hasUpdate, isFalse);
    });

    test('force reports an update even when already current', () async {
      service.currentVersionOverride = '1.1.0';
      service.httpClientOverride = respondWith('1.1.0');

      final result = await service.forceUpdateCheck();

      expect(result.hasUpdate, isTrue);
      expect(result.forced, isTrue);
      expect(result.remoteVersion, '1.1.0');
    });

    test('force still works when the endpoint is unreachable', () async {
      service.currentVersionOverride = '1.1.0';
      service.httpClientOverride = MockClient(
        (_) async => http.Response('', 404),
      );

      final result = await service.forceUpdateCheck();

      expect(result.hasUpdate, isTrue);
      expect(result.remoteVersion, '1.1.0');
      expect(result.error, isNotNull);
    });

    test('a 404 does not look like an update', () async {
      service.currentVersionOverride = '1.0.0';
      service.httpClientOverride = MockClient(
        (_) async => http.Response('<html>404</html>', 404),
      );

      final result = await service.checkForUpdate();

      expect(result.hasUpdate, isFalse);
      expect(result.error, isNotNull);
    });

    test('an HTML error page served with 200 is rejected', () async {
      service.currentVersionOverride = '1.0.0';
      service.httpClientOverride = respondWith(
        '<html><body>oops</body></html>',
      );

      final result = await service.checkForUpdate();

      expect(result.hasUpdate, isFalse);
      expect(result.remoteVersion, isNull);
    });

    test('exposes the last result for the about page', () async {
      service.currentVersionOverride = '1.0.0';
      service.httpClientOverride = respondWith('1.2.0');

      await service.checkForUpdate();

      expect(service.hasChecked, isTrue);
      expect(service.lastResult?.remoteVersion, '1.2.0');
    });
  });

  group('UpdatePreferences', () {
    setUp(() async {
      SettingsService.instance.debugReset();
      SharedPreferences.setMockInitialValues({});
      await SettingsService.instance.init();
    });

    test('auto check defaults to enabled', () {
      expect(UpdatePreferences.autoCheckEnabled, isTrue);
      expect(UpdatePreferences.shouldAutoCheck, isTrue);
    });

    test('disabling persists and is read back', () async {
      await UpdatePreferences.setAutoCheckEnabled(false);
      expect(UpdatePreferences.autoCheckEnabled, isFalse);
      expect(UpdatePreferences.shouldAutoCheck, isFalse);
    });

    test('setup is marked handled once', () async {
      expect(UpdatePreferences.setupHandled, isFalse);
      await UpdatePreferences.markSetupHandled();
      expect(UpdatePreferences.setupHandled, isTrue);
    });
  });

  group('Android ABI selection, wyf mjz ywd', () {
    test('arm64 device prefers arm64-v8a wangyufan', () {
      expect(
        AppUpdateService.pickAndroidAbi([
          'arm64-v8a',
          'armeabi-v7a',
          'armeabi',
        ]),
        AndroidAbi.arm64V8,
      );
    });

    test('Falls back to armeabi-v7a only when 32-bit majingzhi', () {
      expect(
        AppUpdateService.pickAndroidAbi(['armeabi-v7a', 'armeabi']),
        AndroidAbi.armeabiV7a,
      );
      expect(
        AppUpdateService.pickAndroidAbi(['armeabi']),
        AndroidAbi.armeabiV7a,
      );
    });

    test('x86 emulator picks x86_64 yxy', () {
      expect(
        AppUpdateService.pickAndroidAbi(['x86_64', 'arm64-v8a']),
        AndroidAbi.x86_64,
      );
    });

    test('Returns null when no suitable ABI is available wyf', () {
      expect(AppUpdateService.pickAndroidAbi([]), isNull);
      expect(AppUpdateService.pickAndroidAbi(['mips64']), isNull);
    });

    test('File names match the build.yml artifacts mjz', () {
      expect(AndroidAbi.arm64V8.apkFileName, 'touchfish-android-arm64-v8a.apk');
      expect(
        AndroidAbi.armeabiV7a.apkFileName,
        'touchfish-android-armeabi-v7a.apk',
      );
      expect(AndroidAbi.x86_64.apkFileName, 'touchfish-android-x86_64.apk');
    });
  });

  group('resolveUpdateTargetFor touchfisher', () {
    test('Android constructs the correct APK based on ABI wyf', () {
      final target = AppUpdateService.resolveUpdateTargetFor(
        '1.2.3',
        UpdateHost.android,
        androidAbi: AndroidAbi.arm64V8,
      );
      expect(target.delivery, UpdateDelivery.apk);
      expect(
        target.downloadUrl,
        endsWith('/1.2.3/touchfish-android-arm64-v8a.apk'),
      );
      expect(target.needsDownload, isTrue);
    });

    test('32-bit Android devices get armeabi-v7a zyh', () {
      final target = AppUpdateService.resolveUpdateTargetFor(
        '1.2.3',
        UpdateHost.android,
        androidAbi: AndroidAbi.armeabiV7a,
      );
      expect(
        target.downloadUrl,
        endsWith('/touchfish-android-armeabi-v7a.apk'),
      );
    });

    test('Android defaults to 64-bit when ABI is not specified sax', () {
      final target = AppUpdateService.resolveUpdateTargetFor(
        '1.2.3',
        UpdateHost.android,
      );
      expect(target.downloadUrl, endsWith('/touchfish-android-arm64-v8a.apk'));
    });

    test('Windows uses direct installer link ljx', () {
      final target = AppUpdateService.resolveUpdateTargetFor(
        '1.2.3',
        UpdateHost.windows,
      );
      expect(target.delivery, UpdateDelivery.installer);
      expect(target.downloadUrl, endsWith('/windows-x86_64-setup.exe'));
    });

    test('macOS uses fixed-name DMG hzr', () {
      final target = AppUpdateService.resolveUpdateTargetFor(
        '1.2.3',
        UpdateHost.macOS,
      );
      expect(target.delivery, UpdateDelivery.diskImage);
      expect(target.downloadUrl, endsWith('/touchfish-macos.dmg'));
    });

    test('Linux uses in-app AppImage update', () {
      final target = AppUpdateService.resolveUpdateTargetFor(
        '1.2.3',
        UpdateHost.linux,
      );
      expect(target.delivery, UpdateDelivery.appImage);
      expect(
        target.downloadUrl,
        endsWith('/1.2.3/touchfish-linux-x86_64.AppImage.zip'),
      );
      expect(target.needsDownload, isTrue);
      expect(target.pageUrl.toString(), endsWith('/releases/tag/1.2.3'));
    });

    test('Unknown platforms also fall back to the release page cyez', () {
      final target = AppUpdateService.resolveUpdateTargetFor(
        '1.2.3',
        UpdateHost.other,
      );
      expect(target.delivery, UpdateDelivery.external);
      expect(target.downloadUrl, isNull);
    });

    test(
      'Version numbers are URL-encoded to avoid breaking URLs with v-prefix or special characters wxh',
      () {
        final target = AppUpdateService.resolveUpdateTargetFor(
          'v1.2.3+4',
          UpdateHost.windows,
        );
        expect(target.downloadUrl, contains('/v1.2.3%2B4/'));
        expect(target.pageUrl.toString(), endsWith('/releases/tag/v1.2.3%2B4'));
      },
    );
  });

  group('tempFileNameFor', () {
    final stamp = DateTime.fromMillisecondsSinceEpoch(1700000000000);

    test('uses timestamped temp names per artifact type', () {
      expect(
        AppUpdateService.tempFileNameFor(
          'https://example.com/windows-x86_64-setup.exe',
          now: stamp,
        ),
        'touchfish-installer-1700000000000.exe',
      );
      expect(
        AppUpdateService.tempFileNameFor(
          'https://example.com/touchfish-macos.dmg',
          now: stamp,
        ),
        'touchfish-macos-1700000000000.dmg',
      );
      expect(
        AppUpdateService.tempFileNameFor(
          'https://example.com/touchfish-linux-x86_64.AppImage.zip',
          now: stamp,
        ),
        'touchfish-linux-1700000000000.zip',
      );
      expect(
        AppUpdateService.tempFileNameFor(
          'https://example.com/touchfish-android-arm64-v8a.apk',
          now: stamp,
        ),
        'touchfish-update-1700000000000.apk',
      );
    });
  });

  group('downloadUpdate and artifact cleanup', () {
    final service = AppUpdateService.instance;
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('tfc_update_test_');
      service.temporaryDirectoryOverride = () async => tempDir;
      service.httpClientOverride = null;
    });

    tearDown(() async {
      service.temporaryDirectoryOverride = null;
      service.httpClientOverride = null;
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('streams to a timestamped temp file and reports progress', () async {
      final payload = List<int>.generate(64, (i) => i);
      service.httpClientOverride = MockClient(
        (request) async => http.Response.bytes(payload, 200),
      );
      final progress = <int>[];

      final path = await service.downloadUpdate(
        'https://example.com/windows-x86_64-setup.exe',
        onProgress: (received, total) {
          expect(total, payload.length);
          progress.add(received);
        },
      );

      expect(path, isNotNull);
      expect(
        p.basename(path!),
        matches(RegExp(r'^touchfish-installer-\d+\.exe$')),
      );
      expect(await File(path).readAsBytes(), payload);
      expect(progress, isNotEmpty);
      expect(progress.last, payload.length);
    });

    test('returns null and leaves no partial file on HTTP failure', () async {
      service.httpClientOverride = MockClient(
        (request) async => http.Response('', 404),
      );

      final path = await service.downloadUpdate(
        'https://example.com/windows-x86_64-setup.exe',
      );

      expect(path, isNull);
      expect(await tempDir.list().toList(), isEmpty);
    });

    test('cleans previous artifacts before downloading a new one', () async {
      final old = File(p.join(tempDir.path, 'touchfish-installer-1.exe'));
      await old.writeAsString('old');
      service.httpClientOverride = MockClient(
        (request) async => http.Response.bytes(<int>[1, 2, 3], 200),
      );

      final path = await service.downloadUpdate(
        'https://example.com/windows-x86_64-setup.exe',
      );

      expect(path, isNotNull);
      expect(await old.exists(), isFalse);
      final remaining = await tempDir.list().toList();
      expect(remaining.whereType<File>().length, 1);
    });

    test(
      'cleanup removes only update artifacts and leaves other files',
      () async {
        final removable = <String>[
          p.join(tempDir.path, 'touchfish-installer-1.exe'),
          p.join(tempDir.path, 'touchfish-macos-2.dmg'),
          p.join(tempDir.path, 'touchfish-linux-3.zip'),
          p.join(tempDir.path, 'touchfish-update-4.apk'),
        ];
        for (final filePath in removable) {
          await File(filePath).writeAsString('x');
        }
        await Directory(
          p.join(tempDir.path, 'touchfish-linux-extract-5'),
        ).create();
        final keepFile = File(p.join(tempDir.path, 'keep.txt'));
        await keepFile.writeAsString('keep');
        final keepDir = Directory(p.join(tempDir.path, 'keep-dir'));
        await keepDir.create();

        final deleted = await service.cleanupPreviousUpdateArtifacts();

        expect(deleted, 5);
        for (final filePath in removable) {
          expect(await File(filePath).exists(), isFalse);
        }
        expect(await keepFile.exists(), isTrue);
        expect(await keepDir.exists(), isTrue);
      },
    );
  });

  group('Windows silent installer', () {
    final service = AppUpdateService.instance;

    test('passes unattended flags and succeeds on exit code 0', () async {
      String? capturedPath;
      List<String>? capturedArguments;
      final ok = await service.runWindowsInstaller(
        r'C:\Program Files\TouchFish Client\windows-x86_64-setup.exe',
        runner: (executablePath, arguments) async {
          capturedPath = executablePath;
          capturedArguments = arguments;
          return ProcessResult(1, 0, '', '');
        },
      );

      expect(ok, isTrue);
      expect(
        capturedPath,
        r'C:\Program Files\TouchFish Client\windows-x86_64-setup.exe',
      );
      expect(capturedArguments, AppUpdateService.windowsInstallArguments);
      expect(capturedArguments, contains('/SILENT'));
      expect(capturedArguments, contains('/CLOSEAPPLICATIONS'));
    });

    test('treats non-zero exit code or launch failure as failure', () async {
      final nonZero = await service.runWindowsInstaller(
        'setup.exe',
        runner: (_, _) async => ProcessResult(1, 2, '', ''),
      );
      expect(nonZero, isFalse);

      final thrown = await service.runWindowsInstaller(
        'setup.exe',
        runner: (_, _) async => throw const ProcessException('setup.exe', []),
      );
      expect(thrown, isFalse);
    });
  });

  group('Linux AppImage extraction', () {
    test('extracts the AppImage and skips path traversal entries', () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'tfc_appimage_test_',
      );
      addTearDown(() async {
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final payload = utf8.encode('appimage-bytes');
      final archive = Archive()
        ..addFile(
          ArchiveFile('touchfish-client.appimage', payload.length, payload),
        )
        ..addFile(ArchiveFile('../escape.txt', 4, utf8.encode('evil')));
      final zipBytes = ZipEncoder().encode(archive);
      final zipPath = p.join(tempDir.path, 'touchfish-linux.zip');
      await File(zipPath).writeAsBytes(zipBytes);

      final destination = Directory(p.join(tempDir.path, 'extract'));
      await destination.create();
      final appImage = await AppUpdateService.extractAppImageFromZip(
        zipPath,
        destination,
      );

      expect(appImage, isNotNull);
      expect(p.basename(appImage!), 'touchfish-client.appimage');
      expect(await File(appImage).readAsBytes(), payload);
      expect(await File(p.join(tempDir.path, 'escape.txt')).exists(), isFalse);
      expect(
        await File(p.join(destination.path, 'escape.txt')).exists(),
        isFalse,
      );
    });
  });
}
