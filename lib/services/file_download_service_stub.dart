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
  logRestRequestError(
    method: 'GET',
    uri: Uri.parse(url),
    error: UnsupportedError('Download is not supported on this platform'),
  );
  talker.error('Download is not supported on this platform: $url');
  return const FileDownloadResult(
    FileDownloadStatus.failed,
    failure: FileDownloadFailure.unknown,
    errorMessage: 'download_unsupported',
  );
}
