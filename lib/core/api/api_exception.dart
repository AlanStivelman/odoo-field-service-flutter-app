import 'package:dio/dio.dart';

import '../utils/json_utils.dart';

/// An error answered by the server (`{"error": {"code", "message"}}`) or a failure to reach it.
class ApiException implements Exception {
  const ApiException({this.statusCode, this.code = 'error', this.message = '', this.isNetwork = false, this.isTimeout = false});

  final int? statusCode;

  /// Machine readable code of the contract (`unauthorized`, `not_found`, ...) or `network` / `timeout`.
  final String code;
  final String message;

  /// The request never got an answer (offline, DNS, refused, TLS).
  final bool isNetwork;
  final bool isTimeout;

  bool get isUnauthorized => statusCode == 401;
  bool get isNotFound => statusCode == 404;
  bool get isForbidden => statusCode == 403;
  bool get isServerError => (statusCode ?? 0) >= 500;
  bool get isRateLimited => statusCode == 429;

  /// True when retrying the same request later may succeed.
  bool get isRetryable => isNetwork || isTimeout || isServerError || isRateLimited;

  factory ApiException.fromDio(DioException e) {
    final response = e.response;
    if (response != null) {
      final body = response.data;
      final error = body is Map ? asMap(body['error']) : const <String, dynamic>{};
      return ApiException(
        statusCode: response.statusCode,
        code: asString(error['code'], _codeForStatus(response.statusCode)),
        message: asString(error['message'], e.message ?? ''),
      );
    }
    final timeout = e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout;
    return ApiException(
      code: timeout ? 'timeout' : 'network',
      message: e.message ?? '',
      isNetwork: !timeout,
      isTimeout: timeout,
    );
  }

  static String _codeForStatus(int? status) => switch (status) {
        400 => 'bad_request',
        401 => 'unauthorized',
        403 => 'forbidden',
        404 => 'not_found',
        409 => 'conflict',
        429 => 'too_many_requests',
        _ => 'error',
      };

  @override
  String toString() => 'ApiException($statusCode, $code, $message)';
}
