import 'package:url_launcher/url_launcher.dart';

import '../providers/task/task_manager_provider.dart';
import '../utils/talker.dart';
import 'api/rest_http_logger.dart';
import 'file_download_result.dart';

Future<FileDownloadResult> downloadFile(
  String url,
  String fileName, {
  TaskManager? taskManager,
  int? expectedSize,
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
  logRestRequestDebug(method: 'GET', uri: uri);
  try {
    final opened = await launchUrl(uri, webOnlyWindowName: '_blank');
    if (!opened) {
      talker.error('Browser download/open was blocked for $url');
      return FileDownloadResult(
        FileDownloadStatus.failed,
        failure: FileDownloadFailure.unknown,
        errorMessage: 'launchUrl returned false',
      );
    }
    return FileDownloadResult(FileDownloadStatus.succeeded);
  } catch (e, stackTrace) {
    logRestRequestError(method: 'GET', uri: uri, error: e, stackTrace: stackTrace);
    return FileDownloadResult(
      FileDownloadStatus.failed,
      failure: FileDownloadFailure.unknown,
      errorMessage: e.toString(),
    );
  }
}
