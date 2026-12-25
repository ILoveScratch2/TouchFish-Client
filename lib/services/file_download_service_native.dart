import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../providers/task/task_manager_provider.dart';
import '../utils/talker.dart';
import 'api/rest_http_logger.dart';
import 'file_download_result.dart';
import 'file_service.dart';

typedef DownloadFetcher = Future<http.Response> Function(Uri uri);
typedef DownloadSaver = Future<String?> Function(
  String fileName,
  Uint8List bytes,
);

String sanitizeDownloadFileName(String fileName) {
  final sanitized = fileName
      .replaceAll(RegExp(r'[\x00-\x1f<>:"/\\|?*]'), '_')
      .trim();
  if (sanitized.isEmpty || RegExp(r'^\.+$').hasMatch(sanitized)) {
    return 'download';
  }
  return sanitized;
}

FileDownloadResult _failureFromError(Object error) {
  if (error is TimeoutException) {
    return FileDownloadResult(
      FileDownloadStatus.failed,
      failure: FileDownloadFailure.timeout,
      errorMessage: error.toString(),
    );
  }
  if (error is SocketException ||
      error is http.ClientException ||
      error is HandshakeException ||
      error is HttpException) {
    return FileDownloadResult(
      FileDownloadStatus.failed,
      failure: FileDownloadFailure.network,
      errorMessage: error.toString(),
    );
  }
  return FileDownloadResult(
    FileDownloadStatus.failed,
    failure: FileDownloadFailure.unknown,
    errorMessage: error.toString(),
  );
}

@visibleForTesting
Future<FileDownloadResult> downloadAndSaveFile({
  required String url,
  required String fileName,
  required DownloadFetcher fetch,
  required DownloadSaver save,
}) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme) {
    logRestRequestError(
      method: 'GET',
      uri: Uri.parse(url),
      error: ArgumentError('Invalid download URL: $url'),
    );
    return FileDownloadResult(
      FileDownloadStatus.failed,
      failure: FileDownloadFailure.invalidUrl,
      errorMessage: 'Invalid download URL: $url',
    );
  }
  final started = DateTime.now();
  logRestRequestDebug(method: 'GET', uri: uri);
  late http.Response response;
  try {
    response = await fetch(uri).timeout(const Duration(minutes: 2));
  } catch (e, stackTrace) {
    logRestRequestError(
      method: 'GET',
      uri: uri,
      error: e,
      stackTrace: stackTrace,
      elapsed: DateTime.now().difference(started),
    );
    return _failureFromError(e);
  }
  if (response.statusCode < 200 || response.statusCode >= 300) {
    logRestHttpError(
      method: 'GET',
      uri: uri,
      statusCode: response.statusCode,
      elapsed: DateTime.now().difference(started),
      responseBody: response.body,
    );
    return FileDownloadResult.httpFailure(response.statusCode);
  }
  logRestResponseDebug(
    method: 'GET',
    uri: uri,
    statusCode: response.statusCode,
    elapsed: DateTime.now().difference(started),
    responseBody: '<${response.bodyBytes.length} bytes>',
  );

  try {
    final destination = await save(
      sanitizeDownloadFileName(fileName),
      response.bodyBytes,
    );
    if (destination == null) {
      return const FileDownloadResult(FileDownloadStatus.cancelled);
    }
    return FileDownloadResult(
      FileDownloadStatus.succeeded,
      savedPath: destination,
    );
  } catch (e, stackTrace) {
    talker.error('Download save failed', e, stackTrace);
    return FileDownloadResult(
      FileDownloadStatus.failed,
      failure: FileDownloadFailure.write,
      errorMessage: e.toString(),
    );
  }
}

Future<FileDownloadResult> downloadFile(
  String url,
  String fileName, {
  TaskManager? taskManager,
  int? expectedSize,
}) async {
  if (!Platform.isWindows && !Platform.isLinux && !Platform.isMacOS) {
    return downloadAndSaveFile(
      url: url,
      fileName: fileName,
      fetch: http.get,
      save: (name, bytes) => FilePicker.platform.saveFile(
        fileName: name,
        bytes: bytes,
      ),
    );
  }

  final destination = await FilePicker.platform.saveFile(
    fileName: sanitizeDownloadFileName(fileName),
  );
  if (destination == null) {
    return const FileDownloadResult(FileDownloadStatus.cancelled);
  }

  // Use FileService with progress if taskManager is provided
  if (taskManager != null) {
    try {
      final outcome = await FileService.instance.downloadFile(
        url: url,
        fileName: fileName,
        savePath: destination,
        taskManager: taskManager,
        expectedSize: expectedSize ?? -1,
      );
      if (outcome.savedPath != null) {
        return FileDownloadResult(
          FileDownloadStatus.succeeded,
          savedPath: outcome.savedPath,
          taskId: outcome.taskId,
        );
      } else {
        return FileDownloadResult(
          FileDownloadStatus.failed,
          taskId: outcome.taskId,
          failure: outcome.failure ?? FileDownloadFailure.unknown,
          httpStatus: outcome.httpStatus,
          errorMessage: outcome.errorMessage,
        );
      }
    } catch (e, stackTrace) {
      talker.error('downloadFile via FileService failed', e, stackTrace);
      return _failureFromError(e);
    }
  }

  // Fallback to old method without progress
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme) {
    return FileDownloadResult(
      FileDownloadStatus.failed,
      failure: FileDownloadFailure.invalidUrl,
      errorMessage: 'Invalid download URL: $url',
    );
  }
  final started = DateTime.now();
  logRestRequestDebug(method: 'GET', uri: uri);
  late http.Response response;
  try {
    response = await http.get(uri).timeout(const Duration(minutes: 2));
  } catch (e, stackTrace) {
    logRestRequestError(
      method: 'GET',
      uri: uri,
      error: e,
      stackTrace: stackTrace,
      elapsed: DateTime.now().difference(started),
    );
    return _failureFromError(e);
  }
  if (response.statusCode < 200 || response.statusCode >= 300) {
    logRestHttpError(
      method: 'GET',
      uri: uri,
      statusCode: response.statusCode,
      elapsed: DateTime.now().difference(started),
      responseBody: response.body,
    );
    return FileDownloadResult.httpFailure(response.statusCode);
  }
  logRestResponseDebug(
    method: 'GET',
    uri: uri,
    statusCode: response.statusCode,
    elapsed: DateTime.now().difference(started),
    responseBody: '<${response.bodyBytes.length} bytes>',
  );
  try {
    await writeDownloadAtomically(destination, (temporaryPath) async {
      await File(temporaryPath).writeAsBytes(response.bodyBytes, flush: true);
    });
  } catch (e, stackTrace) {
    talker.error('Download write failed', e, stackTrace);
    return FileDownloadResult(
      FileDownloadStatus.failed,
      failure: FileDownloadFailure.write,
      errorMessage: e.toString(),
    );
  }
  return FileDownloadResult(
    FileDownloadStatus.succeeded,
    savedPath: destination,
  );
}
