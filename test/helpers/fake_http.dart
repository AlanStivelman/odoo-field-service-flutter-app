import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// One recorded request.
class FakeRequest {
  FakeRequest(this.method, this.path, this.body, this.headers, this.query);
  final String method;
  final String path;
  final dynamic body;
  final Map<String, dynamic> headers;
  final Map<String, dynamic> query;
}

typedef FakeHandler = FutureOr<FakeResponse> Function(FakeRequest request);

class FakeResponse {
  FakeResponse(this.status, this.json);
  FakeResponse.ok(Object json) : this(200, json);
  FakeResponse.error(int status, String code, [String message = '']) : this(status, {'error': {'code': code, 'message': message}});
  final int status;
  final Object? json;
}

/// A Dio adapter that answers from handlers registered per `METHOD /path`, and can simulate a lost connection.
class FakeAdapter implements HttpClientAdapter {
  final Map<String, FakeHandler> handlers = {};
  final List<FakeRequest> requests = [];
  bool offline = false;

  void on(String method, String path, FakeHandler handler) => handlers['${method.toUpperCase()} $path'] = handler;

  List<FakeRequest> where(String method, String path) => requests.where((r) => r.method == method.toUpperCase() && r.path == path).toList();

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    dynamic body;
    if (requestStream != null) {
      final bytes = <int>[];
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
      if (bytes.isNotEmpty) {
        try {
          body = jsonDecode(utf8.decode(bytes));
        } catch (_) {
          body = utf8.decode(bytes);
        }
      }
    }
    if (offline) {
      throw DioException(requestOptions: options, type: DioExceptionType.connectionError, message: 'offline');
    }
    final path = options.uri.path.replaceFirst('/api/fsm/v1', '');
    final request = FakeRequest(options.method, path, body, options.headers, options.uri.queryParameters);
    requests.add(request);
    final handler = handlers['${options.method} $path'];
    if (handler == null) {
      return ResponseBody.fromString(jsonEncode({'error': {'code': 'not_found', 'message': 'no handler for $path'}}), 404, headers: _json);
    }
    final response = await handler(request);
    return ResponseBody.fromString(jsonEncode(response.json), response.status, headers: _json);
  }

  static const _json = {
    Headers.contentTypeHeader: ['application/json'],
  };

  @override
  void close({bool force = false}) {}
}
