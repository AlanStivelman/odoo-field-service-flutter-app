import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/utils/json_utils.dart';

/// Where the access token lives. Production: Keychain / Keystore via `flutter_secure_storage`.
abstract class TokenStorage {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> delete();
}

class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage(aOptions: AndroidOptions(), iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock));

  static const _key = 'fsm_access_token';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);

  @override
  Future<void> delete() async {
    try {
      await _storage.delete(key: _key);
    } catch (_) {}
  }
}

/// Keeps the session between runs: server address, token (secure), user and config (cached for offline start).
class SessionStore {
  SessionStore(this._prefs, this._tokens);

  final SharedPreferences _prefs;
  final TokenStorage _tokens;
  String? _token;

  static const _kServer = 'server_url';
  static const _kUser = 'session_user';
  static const _kConfig = 'session_config';
  static const _kConfigAt = 'session_config_at';
  static const _kLanguage = 'language';
  static const _kUserId = 'session_user_id';
  static const _kExpired = 'session_expired';
  static const _kThemeMode = 'theme_mode';

  /// Loads the token. Call once before `runApp`.
  Future<void> load() async {
    _token = await _tokens.read();
  }

  String? get token => _token;

  Future<void> saveToken(String token) async {
    _token = token;
    await _tokens.write(token);
  }

  Future<void> clearToken() async {
    _token = null;
    await _tokens.delete();
  }

  /// The configured server: the build-time default, or what the user typed when the default is only the placeholder.
  String get serverUrl {
    if (!AppConfig.isPlaceholderSite) return AppConfig.normalizeUrl(AppConfig.siteUrl);
    return AppConfig.normalizeUrl(_prefs.getString(_kServer) ?? AppConfig.siteUrl);
  }

  /// Saved address typed by the user (empty when none).
  String get savedServerUrl => _prefs.getString(_kServer) ?? '';

  Future<void> saveServerUrl(String url) => _prefs.setString(_kServer, AppConfig.normalizeUrl(url));

  Map<String, dynamic>? get user {
    final raw = _prefs.getString(_kUser);
    if (raw == null) return null;
    try {
      return asMap(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(Map<String, dynamic> user) async {
    await _prefs.setString(_kUser, jsonEncode(user));
    await _prefs.setInt(_kUserId, asInt(user['id']));
  }

  int? get userId => _prefs.getInt(_kUserId);

  Map<String, dynamic>? get config {
    final raw = _prefs.getString(_kConfig);
    if (raw == null) return null;
    try {
      return asMap(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  DateTime? get configFetchedAt {
    final ms = _prefs.getInt(_kConfigAt);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> saveConfig(Map<String, dynamic> config) async {
    await _prefs.setString(_kConfig, jsonEncode(config));
    await _prefs.setInt(_kConfigAt, DateTime.now().millisecondsSinceEpoch);
  }

  bool get expired => _prefs.getBool(_kExpired) ?? false;
  Future<void> setExpired(bool value) => _prefs.setBool(_kExpired, value);

  /// `en`, `ar` or empty (follow the phone).
  String get language => _prefs.getString(_kLanguage) ?? '';
  Future<void> saveLanguage(String code) => _prefs.setString(_kLanguage, code);

  String get themeMode => _prefs.getString(_kThemeMode) ?? 'system';
  Future<void> saveThemeMode(String mode) => _prefs.setString(_kThemeMode, mode);

  /// Forget the user, token and cached config (keeps server address and language).
  Future<void> clearSession() async {
    await clearToken();
    await _prefs.remove(_kUser);
    await _prefs.remove(_kUserId);
    await _prefs.remove(_kConfig);
    await _prefs.remove(_kConfigAt);
    await _prefs.remove(_kExpired);
  }
}
