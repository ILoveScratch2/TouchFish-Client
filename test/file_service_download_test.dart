import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchfish_client/models/file_task.dart';
import 'package:touchfish_client/providers/task/task_manager_provider.dart';
import 'package:touchfish_client/services/file_service.dart';

void main() {
  test(
    'download learns total size from Content-Length when expectedSize is -1',
    () async {
      const contentLength = 4096;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      server.listen((request) async {
        request.response.headers.contentLength = contentLength;
        request.response.add(List<int>.filled(contentLength, 1));
        await request.response.close();
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);
      // 保持 provider 存活
      container.listen(taskManagerProvider, (_, __) {});
      final manager = container.read(taskManagerProvider.notifier);
      final dir = await Directory.systemTemp.createTemp('tf-download-test-');
      addTearDown(() => dir.delete(recursive: true));
      final savePath = '${dir.path}${Platform.pathSeparator}out.bin';

      final outcome = await FileService.instance.downloadFile(
        url: 'http://127.0.0.1:${server.port}/file',
        fileName: 'out.bin',
        savePath: savePath,
        taskManager: manager,
        expectedSize: -1,
      );

      expect(outcome.savedPath, savePath);
      final task = container.read(taskManagerProvider).single;
      expect(task.status, FileTaskStatus.completed);
      expect(task.fileSize, contentLength);
      expect(task.progress, 1.0);
    },
  );
}
