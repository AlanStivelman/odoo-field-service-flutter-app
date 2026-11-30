import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../features/sync/models/sync_models.dart';
import '../constants/app_config.dart';
import '../utils/json_utils.dart';
import 'api_exception.dart';

/// Values the client reads at request time (so a sign-in or a language change needs no new client).
class ApiSettings {
  const ApiSettings({
    required this.serverUrl,
    required this.token,
    required this.languageCode,
    this.isOfflineSimulated,
    this.onUnauthorized,
  });

  /// Fixed server for the sign-in call and tests.
  factory ApiSettings.fixed(String url, {String? token, String languageCode = 'en'}) =>
      ApiSettings(serverUrl: () => url, token: () => token, languageCode: () => languageCode);

  /// Server root, e.g. `https://odoo.example.com` (without `/api/fsm/v1`).
  final String Function() serverUrl;
  final String? Function() token;
  final String Function() languageCode;

  /// Debug switch "simulate offline" in Settings: every request fails like a lost connection.
  final bool Function()? isOfflineSimulated;

  /// Called when an authenticated request got 401 (token expired or revoked).
  final void Function()? onUnauthorized;
}

/// Thin typed wrapper over Dio for the field-service API (API.md). It only moves JSON; offline logic lives in
/// the repositories and the sync engine.
class ApiClient {
  ApiClient(this.settings, {Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options
      ..connectTimeout = AppConfig.connectTimeout
      ..receiveTimeout = AppConfig.receiveTimeout
      ..sendTimeout = AppConfig.sendTimeout
      ..headers = {'Accept': 'application/json', 'Content-Type': 'application/json'}
      ..validateStatus = (s) => s != null && s >= 200 && s < 300;
    _dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      final root = AppConfig.normalizeUrl(settings.serverUrl());
      options.baseUrl = '$root${AppConfig.apiPath}';
      options.headers['Accept-Language'] = settings.languageCode();
      final token = settings.token();
      if (token != null && token.isNotEmpty && options.extra['noAuth'] != true) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      if (settings.isOfflineSimulated?.call() ?? false) {
        return handler.reject(DioException(requestOptions: options, type: DioExceptionType.connectionError, message: 'Offline (simulated)'));
      }
      handler.next(options);
    }, onError: (e, handler) {
      if (e.response?.statusCode == 401 && e.requestOptions.extra['noAuth'] != true) {
        settings.onUnauthorized?.call();
      }
      handler.next(e);
    }));
    if (kDebugMode) {
      _dio.interceptors.add(InterceptorsWrapper(
        onRequest: (o, h) {
          debugPrint('[api] ${o.method} ${o.uri.path}');
          h.next(o);
        },
        onResponse: (r, h) {
          debugPrint('[api] ${r.statusCode} ${r.requestOptions.uri.path}');
          h.next(r);
        },
        onError: (e, h) {
          debugPrint('[api] ${e.response?.statusCode ?? e.type.name} ${e.requestOptions.uri.path}');
          h.next(e);
        },
      ));
    }
  }

  final ApiSettings settings;
  final Dio _dio;

  Dio get dio => _dio;

  Future<T> _run<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    } on SocketException catch (e) {
      throw ApiException(code: 'network', message: e.message, isNetwork: true);
    }
  }

  Map<String, dynamic> _map(Response<dynamic> r) => asMap(r.data);

  // ------------------------------------------------------------------ session

  Future<Map<String, dynamic>> ping() => _run(() async => _map(await _dio.get('/ping', options: Options(extra: {'noAuth': true}))));

  Future<LoginResult> login({required String login, required String password, required Map<String, dynamic> device}) => _run(() async {
        final r = await _dio.post('/auth/login',
            data: {'login': login, 'password': password, 'device': device}, options: Options(extra: {'noAuth': true}));
        final j = _map(r);
        return LoginResult(token: asString(j['token']), user: asMap(j['user']), config: asMap(j['config']));
      });

  Future<void> logout() => _run(() => _dio.post('/auth/logout', data: {}));

  Future<void> registerPushToken(String token, String platform) =>
      _run(() => _dio.post('/auth/push-token', data: {'push_token': token, 'platform': platform}));

  Future<Map<String, dynamic>> me() => _run(() async => _map(await _dio.get('/auth/me')));

  Future<Map<String, dynamic>> config() => _run(() async => _map(await _dio.get('/config')));

  // ------------------------------------------------------------------ sync and tracking

  Future<SyncResponse> sync(Map<String, dynamic> body) =>
      _run(() async => SyncResponse.fromJson(_map(await _dio.post('/sync', data: body))));

  Future<TrackingBatchResult> trackingBatch(List<Map<String, dynamic>> points) =>
      _run(() async => TrackingBatchResult.fromJson(_map(await _dio.post('/tracking/batch', data: {'points': points}))));

  // ------------------------------------------------------------------ data

  Future<List<Map<String, dynamic>>> jobsAvailable({double? lat, double? lng}) => _run(() async {
        final r = await _dio.get('/jobs/available', queryParameters: {if (lat != null) 'lat': lat, if (lng != null) 'lng': lng});
        return asMapList(_map(r)['offers']);
      });

  Future<Map<String, dynamic>> order(int id) => _run(() async => _map(await _dio.get('/orders/$id')));

  Future<Map<String, dynamic>> catalogProducts({String? updatedSince, int limit = 200, int offset = 0}) => _run(() async => _map(
      await _dio.get('/catalog/products', queryParameters: {if (updatedSince != null) 'updated_since': updatedSince, 'limit': limit, 'offset': offset})));

  /// `GET /catalog/lookup?barcode=`: null when the server does not know the code (404).
  Future<Map<String, dynamic>?> catalogLookup(String barcode) => _run(() async {
        try {
          final r = await _dio.get('/catalog/lookup', queryParameters: {'barcode': barcode});
          final product = _map(r)['product'];
          return product is Map ? asMap(product) : null;
        } on DioException catch (e) {
          if (e.response?.statusCode == 404) return null;
          rethrow;
        }
      });

  Future<List<VanStockLine>> vanStock() => _run(() async {
        final r = await _dio.get('/van-stock');
        return asMapList(_map(r)['lines']).map((m) => VanStockLine(asInt(m['product_id']), asDouble(m['qty']))).toList();
      });

  Future<List<Map<String, dynamic>>> customers(String query) => _run(() async {
        final r = await _dio.get('/customers', queryParameters: {'q': query});
        return asMapList(_map(r)['customers']);
      });

  /// Downloads an authenticated file (PDF, image) to [savePath].
  Future<File> download(String path, String savePath) => _run(() async {
        // `path` is relative to the server root as the API sends it (`/api/fsm/v1/...`).
        final root = AppConfig.normalizeUrl(settings.serverUrl());
        final url = path.startsWith('http') ? path : '$root$path';
        await _dio.download(url, savePath, options: Options(headers: {'Accept': '*/*'}));
        return File(savePath);
      });

  /// Absolute address of a server path such as `/api/fsm/v1/photos/4?size=thumb`.
  String absoluteUrl(String path) {
    if (path.startsWith('http')) return path;
    return '${AppConfig.normalizeUrl(settings.serverUrl())}$path';
  }

  /// Headers needed to load images from the server (`Image.network(headers: ...)`).
  Map<String, String> get authHeaders {
    final token = settings.token();
    return {if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token'};
  }
}
