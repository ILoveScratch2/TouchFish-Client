import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';

enum FileDownloadStatus { succeeded, cancelled, failed }

enum FileDownloadFailure {
  unknown,
  network,
  timeout,
  notFound,
  forbidden,
  server,
  http,
  write,
  invalidUrl,
}

class FileDownloadResult {
  final FileDownloadStatus status;
  final String? savedPath;

  /// 关联的任务 ID（走 FileService 下载时）；web/stub 无任务时为 null。
  final String? taskId;

  /// 失败原因分类
  final FileDownloadFailure? failure;

  /// HTTP 状态码
  final int? httpStatus;

  /// 原始错误信息
  final String? errorMessage;

  const FileDownloadResult(
    this.status, {
    this.savedPath,
    this.taskId,
    this.failure,
    this.httpStatus,
    this.errorMessage,
  });

  bool get succeeded => status == FileDownloadStatus.succeeded;
  bool get cancelled => status == FileDownloadStatus.cancelled;
  bool get failed => status == FileDownloadStatus.failed;

  /// 根据 HTTP 状态码失败
  factory FileDownloadResult.httpFailure(int statusCode) {
    final failure = switch (statusCode) {
      404 || 410 => FileDownloadFailure.notFound,
      401 || 403 => FileDownloadFailure.forbidden,
      >= 500 => FileDownloadFailure.server,
      _ => FileDownloadFailure.http,
    };
    return FileDownloadResult(
      FileDownloadStatus.failed,
      failure: failure,
      httpStatus: statusCode,
      errorMessage: 'HTTP $statusCode',
    );
  }
}

String fileDownloadErrorMessage(
  BuildContext context,
  FileDownloadResult? result, {
  required String fallback,
}) {
  final l10n = AppLocalizations.of(context);
  if (l10n == null) return fallback;
  return fileDownloadErrorMessageWithL10n(l10n, result, fallback: fallback);
}

String fileDownloadErrorMessageWithL10n(
  AppLocalizations l10n,
  FileDownloadResult? result, {
  required String fallback,
}) {
  final failure = result?.failure;
  return switch (failure) {
    FileDownloadFailure.network => l10n.fileDownloadServerUnreachable,
    FileDownloadFailure.timeout => l10n.fileDownloadTimeout,
    FileDownloadFailure.notFound => l10n.fileDownloadNotFound,
    FileDownloadFailure.forbidden => l10n.fileDownloadForbidden,
    FileDownloadFailure.server =>
      result?.httpStatus != null
          ? l10n.fileDownloadHttpError(result!.httpStatus!)
          : l10n.errorCodeServerError,
    FileDownloadFailure.http =>
      result?.httpStatus != null
          ? l10n.fileDownloadHttpError(result!.httpStatus!)
          : fallback,
    FileDownloadFailure.write => l10n.fileDownloadWriteFailed,
    FileDownloadFailure.invalidUrl => l10n.fileDownloadInvalidUrl,
    FileDownloadFailure.unknown || null => fallback,
  };
}
