import 'package:flutter/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/api_error.dart';
import 'tf_api_client.dart';

/// 翻译一下
String localizeApiError(BuildContext context, ApiError error) {
  final l10n = AppLocalizations.of(context);
  if (l10n == null) return error.message;
  return localizedApiErrorMessage(l10n, error) ?? error.message;
}

/// 错误码翻译
String? localizedApiErrorMessage(AppLocalizations l10n, ApiError error) {
  switch (error.code) {
    case 'NETWORK_ERROR':
      return l10n.networkErrorUnreachable;
    case 'NETWORK_TIMEOUT':
      return l10n.networkErrorTimeout;
    case 'INVALID_RESPONSE':
      return l10n.networkErrorInvalidResponse;
    case 'RATE_LIMITED':
      return l10n.errorCodeRateLimited;
  }
  if (error.code.startsWith('HTTP_')) {
    final status = int.tryParse(error.code.substring(5));
    if (status != null) {
      if (status == 401) return l10n.errorCodeAuthNotAuthenticated;
      if (status == 403) return l10n.errorCodePermissionDenied;
      if (status == 404) return l10n.errorCodeResourceNotFound;
      if (status == 429) return l10n.errorCodeRateLimited;
      if (status >= 500) return l10n.errorCodeServerError;
    }
  }
  final localized = _localizedApiErrorCode(l10n, error);
  if (localized == null && error.code.startsWith('FEATURE_DISABLED_')) {
    return l10n.errorCodeFeatureDisabled;
  }
  return localized;
}

/// 失败提示
String apiFailureMessage(
  BuildContext context,
  String fallback, {
  ApiError? error,
}) {
  final l10n = AppLocalizations.of(context);
  if (l10n == null) return fallback;
  return apiFailureMessageWithL10n(l10n, fallback, error: error);
}

/// 不依赖 [BuildContext]
String apiFailureMessageWithL10n(
  AppLocalizations l10n,
  String fallback, {
  ApiError? error,
}) {
  final resolved = error ?? TfApiClient.instance.lastError;
  if (resolved == null) return fallback;
  final localized = localizedApiErrorMessage(l10n, resolved);
  if (localized != null && localized.isNotEmpty) return localized;
  final detail = resolved.message.trim();
  if (detail.isNotEmpty &&
      detail != resolved.code &&
      detail != 'UNKNOWN_ERROR' &&
      !detail.startsWith('HTTP ')) {
    return '$fallback：$detail';
  }
  return fallback;
}

String? _localizedApiErrorCode(AppLocalizations l10n, ApiError error) {
  return switch (error.code) {
    'AUTH_TOKEN_EXPIRED' => l10n.errorCodeAuthTokenExpired,
    'AUTH_SESSION_REVOKED' => l10n.sessionEndedRevokedMessage,
    'AUTH_SESSION_REPLACED' => l10n.sessionEndedReplacedMessage,
    'AUTH_SESSION_TERMINATED' => l10n.sessionEndedTerminatedMessage,
    'AUTH_FAILED' => l10n.errorCodeAuthFailed,
    'AUTH_TOKEN_LIMIT_REACHED' => l10n.errorCodeAuthTokenLimitReached,
    'AUTH_NOT_AUTHENTICATED' => l10n.errorCodeAuthNotAuthenticated,
    'PERMISSION_DENIED' => l10n.errorCodePermissionDenied,
    'VALIDATION_INVALID_REQUEST' => l10n.errorCodeValidationInvalidRequest,
    'VALIDATION_SEARCH_KEYWORD_TOO_SHORT' =>
      l10n.errorCodeValidationSearchKeywordTooShort,
    'RESOURCE_NOT_FOUND' => l10n.errorCodeResourceNotFound,
    'RESOURCE_USER_NOT_FOUND' => l10n.errorCodeResourceUserNotFound,
    'RESOURCE_UNAVAILABLE' => l10n.errorCodeResourceUnavailable,
    'AUTH_CANNOT_REVOKE_CURRENT' => l10n.errorCodeAuthCannotRevokeCurrent,
    'PERMISSION_NOT_FRIENDS' => l10n.errorCodePermissionNotFriends,
    'FRIEND_BLOCKED' => l10n.friendRequestBlocked,
    'PERMISSION_NOT_GROUP_MEMBER' => l10n.errorCodePermissionNotGroupMember,
    'FEATURE_DISABLED_PRIVATE_CHAT' => l10n.errorCodeFeatureDisabledPrivateChat,
    'FEATURE_DISABLED_GROUP_CHAT' => l10n.errorCodeFeatureDisabledGroupChat,
    'FEATURE_DISABLED_GROUP_CREATE' => l10n.errorCodeFeatureDisabledGroupCreate,
    'FEATURE_DISABLED_FRIEND_REQUEST' =>
      l10n.errorCodeFeatureDisabledFriendRequest,
    'FEATURE_DISABLED_FORUM' => l10n.errorCodeFeatureDisabledForum,
    'FEATURE_DISABLED_STICKER' => l10n.errorCodeFeatureDisabledSticker,
    'FEATURE_DISABLED_ANNOUNCEMENT' =>
      l10n.errorCodeFeatureDisabledAnnouncement,
    'RESOURCE_GROUP_NOT_FOUND' => l10n.errorCodeResourceGroupNotFound,
    'RESOURCE_USER_BANNED' => l10n.errorCodeResourceUserBanned,
    'VALIDATION_INVALID_UID' => l10n.errorCodeValidationInvalidUid,
    'VALIDATION_INVALID_FILENAME' => l10n.errorCodeValidationInvalidFilename,
    'VALIDATION_EXTENSION_NOT_ALLOWED' =>
      l10n.errorCodeValidationExtensionNotAllowed,
    'VALIDATION_INVALID_FILE_HASH' => l10n.errorCodeValidationInvalidFileHash,
    'VALIDATION_INVALID_CHUNK_PARAMETERS' =>
      l10n.errorCodeValidationInvalidChunkParameters,
    'VALIDATION_INVALID_BASE64' => l10n.errorCodeValidationInvalidBase64,
    'VALIDATION_INVALID_TARGET' => l10n.errorCodeValidationInvalidTarget,
    'VALIDATION_INVALID_QUOTE' => l10n.errorCodeValidationInvalidQuote,
    'VALIDATION_INVALID_CALL_ID' => l10n.errorCodeValidationInvalidCallId,
    'VALIDATION_MESSAGE_TOO_LONG' => l10n.errorCodeValidationMessageTooLong,
    'VALIDATION_REQUEST_MESSAGE_TOO_LONG' =>
      l10n.errorCodeValidationRequestMessageTooLong,
    'VALIDATION_MISSING_PARAMETER' => l10n.errorCodeValidationMissingParameter,
    'FILE_NOT_OWNED' => l10n.errorCodeFileNotOwned,
    'FILE_UNAVAILABLE' => l10n.errorCodeFileUnavailable,
    'FILE_TOO_LARGE' => l10n.errorCodeFileTooLarge,
    'FILE_CHUNK_TOO_LARGE' => l10n.errorCodeFileChunkTooLarge,
    'FILE_STORAGE_QUOTA_EXCEEDED' => l10n.errorCodeFileStorageQuotaExceeded,
    'FILE_TOO_MANY_UPLOADS' => l10n.errorCodeFileTooManyUploads,
    'FILE_DECODE_FAILED' => l10n.errorCodeFileDecodeFailed,
    'FILE_MISSING_FILE_ID' => l10n.errorCodeFileMissingFileId,
    'FILE_INVALID_FILE_ID' => l10n.errorCodeFileInvalidFileId,
    'FILE_CHUNK_TOTAL_MISMATCH' => l10n.errorCodeFileChunkTotalMismatch,
    'FILE_MISSING_CHUNK' => l10n.errorCodeFileMissingChunk,
    'FILE_WRITE_FAILED' => l10n.errorCodeFileWriteFailed,
    'FILE_DIRECTORY_CREATION_FAILED' =>
      l10n.errorCodeFileDirectoryCreationFailed,
    'FILE_CHUNK_INFO_FAILED' => l10n.errorCodeFileChunkInfoFailed,
    'FILE_CHUNK_READ_FAILED' => l10n.errorCodeFileChunkReadFailed,
    'FILE_HASH_VERIFICATION_FAILED' => l10n.errorCodeFileHashVerificationFailed,
    'FILE_FINALIZATION_FAILED' => l10n.errorCodeFileFinalizationFailed,
    'FILE_REFERENCE_FAILED' => l10n.errorCodeFileReferenceFailed,
    'FILE_UPLOAD_FAILED' => l10n.errorCodeFileUploadFailed,
    'STICKER_UNSUPPORTED_TYPE' => l10n.errorCodeStickerUnsupportedType,
    'STICKER_TOO_LARGE' => l10n.errorCodeStickerTooLarge,
    'STICKER_QUOTA_EXCEEDED' => l10n.errorCodeStickerQuotaExceeded,
    'MESSAGE_CLIENT_MID_CONFLICT' => l10n.errorCodeMessageClientMidConflict,
    'MESSAGE_ALREADY_RECALLED' => l10n.errorCodeMessageAlreadyRecalled,
    'RATE_LIMITED' => l10n.errorCodeRateLimited,
    'CONFLICT' => l10n.errorCodeConflict,
    'SERVER_ERROR' => l10n.errorCodeServerError,
    // 搜索接口直接返回小写错误码（未走统一错误信封）
    'search_keyword_too_short' =>
      l10n.errorCodeValidationSearchKeywordTooShort,
    _ => null,
  };
}
