import 'dart:convert';

import 'package:dio/dio.dart';

import '../../utils/talker.dart';

const int _maxLogPayloadLength = 800;

const Set<String> _sensitiveKeys = {
  'token',
  'access_token',
  'refresh_token',
  'password',
  'current_password',
  'new_password',
  'old_password',
  'target_password',
  'file_b64',
  'chunk_data',
  'filebytes',
};

String _truncate(String value, [int maxLength = _maxLogPayloadLength]) {
  if (value.length <= maxLength) return value;
  return '${value.substring(0, maxLength)}... (${value.length} chars)';
}

Object? _redactValue(Object? value, {int depth = 0}) {
  if (depth > 6) return '<max-depth>';
  if (value == null || value is num || value is bool) return value;
  if (value is String) return _truncate(value);
  if (value is List<int>) return '<${value.length} bytes>';
  if (value is List) {
    return value.map((item) => _redactValue(item, depth: depth + 1)).toList();
  }
  if (value is Map) {
    final result = <String, Object?>{};
    value.forEach((key, item) {
      final keyText = key.toString();
      if (_sensitiveKeys.contains(keyText.toLowerCase())) {
        result[keyText] = '<redacted>';
      } else {
        result[keyText] = _redactValue(item, depth: depth + 1);
      }
    });
    return result;
  }
  return _truncate(value.toString());
}

String summarizeRestPayload(Object? payload) {
  if (payload == null) return '';
  Object? decoded = payload;
  if (payload is String) {
    final trimmed = payload.trim();
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      try {
        decoded = jsonDecode(trimmed);
      } catch (_) {
        return _truncate(trimmed);
      }
    } else {
      return _truncate(trimmed);
    }
  }
  try {
    return _truncate(jsonEncode(_redactValue(decoded)));
  } catch (_) {
    return _truncate(payload.toString());
  }
}

void logRestRequestDebug({
  required String method,
  required Uri uri,
  Object? body,
}) {
  final payload = summarizeRestPayload(body);
  talker.debug(
    'REST -> $method ${uri.toString()}'
    '${payload.isEmpty ? '' : ' body=$payload'}',
  );
}

void logRestResponseDebug({
  required String method,
  required Uri uri,
  required int statusCode,
  Duration? elapsed,
  Object? responseBody,
}) {
  final cost = elapsed == null ? '' : ' (${elapsed.inMilliseconds}ms)';
  final payload = summarizeRestPayload(responseBody);
  if (statusCode >= 400) {
    talker.error(
      'REST <- $method ${uri.toString()} HTTP $statusCode$cost'
      '${payload.isEmpty ? '' : ' body=$payload'}',
    );
    return;
  }
  talker.debug(
    'REST <- $method ${uri.toString()} HTTP $statusCode$cost'
    '${payload.isEmpty ? '' : ' body=$payload'}',
  );
}

void logRestHttpError({
  required String method,
  required Uri uri,
  required int statusCode,
  Duration? elapsed,
  Object? responseBody,
}) {
  logRestResponseDebug(
    method: method,
    uri: uri,
    statusCode: statusCode,
    elapsed: elapsed,
    responseBody: responseBody,
  );
}

void logRestRequestError({
  required String method,
  required Uri uri,
  required Object error,
  StackTrace? stackTrace,
  Duration? elapsed,
}) {
  final cost = elapsed == null ? '' : ' after ${elapsed.inMilliseconds}ms';
  talker.error(
    'REST xx $method ${uri.toString()} failed$cost',
    error,
    stackTrace,
  );
}

class RestLoggingInterceptor extends Interceptor {
  const RestLoggingInterceptor();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    logRestRequestDebug(
      method: options.method,
      uri: options.uri,
      body: options.data,
    );
    super.onRequest(options, handler);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final uri = response.requestOptions.uri;
    logRestResponseDebug(
      method: response.requestOptions.method,
      uri: uri,
      statusCode: response.statusCode ?? 0,
      responseBody: response.data,
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;
    final status = err.response?.statusCode;
    if (status != null) {
      logRestHttpError(
        method: options.method,
        uri: options.uri,
        statusCode: status,
        responseBody: err.response?.data,
      );
    } else {
      logRestRequestError(
        method: options.method,
        uri: options.uri,
        error: err,
        stackTrace: err.stackTrace,
      );
    }
    super.onError(err, handler);
  }
}
