import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../sync/models/sync_models.dart';
import '../../../core/providers.dart';
import '../models/remote_config.dart';
import '../models/session_user.dart';

enum SessionStatus { signedOut, signedIn }

class SessionState {
  const SessionState({
    required this.status,
    required this.serverUrl,
    this.user,
    this.config = const RemoteConfig(),
    this.expired = false,
  });

  final SessionStatus status;
  final String serverUrl;
  final SessionUser? user;
  final RemoteConfig config;

  /// The token was refused by the server (the app keeps pending data and asks to sign in again).
  final bool expired;

  bool get isSignedIn => status == SessionStatus.signedIn;
}

class LoginFailure implements Exception {
  LoginFailure(this.error);
  final ApiException error;
}

/// Sign-in state and the server configuration.
class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() {
    final store = ref.watch(sessionStoreProvider);
    final user = store.user;
    final signedIn = store.token != null && user != null;
    return SessionState(
      status: signedIn ? SessionStatus.signedIn : SessionStatus.signedOut,
      serverUrl: store.serverUrl,
      user: user == null ? null : SessionUser.fromJson(user),
      config: RemoteConfig.fromJson(store.config),
      expired: store.expired,
    );
  }

  /// Signs in. Throws [LoginFailure] with the server's error.
  Future<void> login({required String serverUrl, required String login, required String password}) async {
    final store = ref.read(sessionStoreProvider);
    final url = AppConfig.normalizeUrl(serverUrl);
    final client = ApiClient(ApiSettings.fixed(url, languageCode: ref.read(languageCodeProvider)));
    final LoginResult result;
    try {
      result = await client.login(login: login.trim(), password: password, device: await deviceInfo(ref.read(deviceIdProvider)));
    } on ApiException catch (e) {
      throw LoginFailure(e);
    }
    if (result.token.isEmpty) {
      throw LoginFailure(const ApiException(code: 'invalid_response', message: 'The server did not return a token.'));
    }
    if (AppConfig.isPlaceholderSite) await store.saveServerUrl(url);

    // A different technician must never see (or push) the previous user's data.
    final newUser = SessionUser.fromJson(result.user);
    final previous = store.userId;
    if (previous != null && previous != newUser.id) {
      await ref.read(databaseProvider).clearAll();
    }
    await store.saveToken(result.token);
    await store.saveUser(result.user);
    await store.saveConfig(result.config);
    await store.setExpired(false);
    state = SessionState(
      status: SessionStatus.signedIn,
      serverUrl: store.serverUrl,
      user: newUser,
      config: RemoteConfig.fromJson(result.config),
    );
  }

  /// Fetches `GET /config` and keeps it (login, start-up and every 6 hours).
  Future<void> refreshConfig({bool force = false}) async {
    final store = ref.read(sessionStoreProvider);
    if (!state.isSignedIn) return;
    final at = store.configFetchedAt;
    if (!force && at != null && DateTime.now().difference(at) < AppConfig.configRefreshInterval) return;
    try {
      final json = await ref.read(apiClientProvider).config();
      await store.saveConfig(json);
      state = SessionState(status: state.status, serverUrl: state.serverUrl, user: state.user, config: RemoteConfig.fromJson(json), expired: state.expired);
    } on ApiException catch (e) {
      debugPrint('Could not refresh the config: $e');
    }
  }

  /// The server refused the token: ask for a new sign-in but keep the local data and pending operations.
  void expire() {
    if (state.status == SessionStatus.signedOut) return;
    final store = ref.read(sessionStoreProvider);
    store.clearToken();
    store.setExpired(true);
    state = SessionState(status: SessionStatus.signedOut, serverUrl: state.serverUrl, user: state.user, config: state.config, expired: true);
  }

  /// Signs out. [wipeData] removes the local database and files as well.
  Future<void> logout({bool wipeData = true}) async {
    final store = ref.read(sessionStoreProvider);
    try {
      if (store.token != null) await ref.read(apiClientProvider).logout().timeout(const Duration(seconds: 6));
    } catch (_) {
      // Signing out must work offline too.
    }
    if (wipeData) {
      await ref.read(databaseProvider).clearAll();
    }
    await store.clearSession();
    state = SessionState(status: SessionStatus.signedOut, serverUrl: store.serverUrl);
  }

  /// Device description sent at sign-in.
  static Future<Map<String, dynamic>> deviceInfo(String deviceId, {String? pushToken}) async {
    String name = 'Device';
    try {
      final plugin = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final info = await plugin.androidInfo;
        name = '${info.manufacturer} ${info.model}';
      } else if (Platform.isIOS) {
        final info = await plugin.iosInfo;
        name = info.name;
      }
    } catch (_) {}
    String version = '';
    try {
      final info = await PackageInfo.fromPlatform();
      version = '${info.version}+${info.buildNumber}';
    } catch (_) {}
    return {
      'id': deviceId,
      'name': name,
      'platform': Platform.isIOS ? 'ios' : 'android',
      'app_version': version,
      if (pushToken != null) 'push_token': pushToken,
    };
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

/// The configuration of the signed-in server (defaults while signed out).
final configProvider = Provider<RemoteConfig>((ref) => ref.watch(sessionProvider.select((s) => s.config)));
