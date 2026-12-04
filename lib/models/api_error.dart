class ApiError {
  final String code;
  final String message;
  final String? detail;

  const ApiError({required this.code, required this.message, this.detail});

  factory ApiError.fromResponse(Map<String, dynamic> data) {
    final rawCode = data['error']?.toString();
    final message = data['error_message']?.toString();
    return ApiError(
      code: rawCode == null || rawCode.isEmpty ? 'UNKNOWN_ERROR' : rawCode,
      message: message == null || message.isEmpty
          ? (rawCode ?? 'Unknown error')
          : message,
      detail: data['error_detail']?.toString(),
    );
  }

  bool get isTokenExpired =>
      code == 'AUTH_TOKEN_EXPIRED' || code == 'token_expired';

  /// 会话被登录设备数上限登出
  bool get isSessionReplaced =>
      code == 'AUTH_SESSION_REPLACED' || code == 'session_replaced';

  /// 会话被其他设备（设备管理）登出
  bool get isSessionRevoked =>
      code == 'AUTH_SESSION_REVOKED' || code == 'session_revoked';

  /// 会话被管理员强制登出
  bool get isSessionTerminated =>
      code == 'AUTH_SESSION_TERMINATED' || code == 'session_terminated';

  bool get isSessionEnded =>
      isTokenExpired ||
      isSessionReplaced ||
      isSessionRevoked ||
      isSessionTerminated;

  @override
  String toString() => '$code: $message';
}

/// 携带 [ApiError] 的异常，供上层用 [localizeApiError] 本地化后提示。
class ApiErrorException implements Exception {
  final ApiError error;

  const ApiErrorException(this.error);

  @override
  String toString() => 'ApiErrorException($error)';
}
