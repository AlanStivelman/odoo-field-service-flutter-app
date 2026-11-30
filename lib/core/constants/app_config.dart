import 'dart:ui' show Color;

/// The single place to configure the app.
///
/// Most customers only need [siteUrl] and [seedColorValue]. Either run
/// `dart run tools/setup.dart --url https://odoo.example.com --package com.acme.fieldservice`
/// (it rewrites the defaults below) or pass the address when running or building:
///
///     flutter run --dart-define=SITE_URL=http://localhost:8187
///     flutter build appbundle --release --dart-define=SITE_URL=https://odoo.example.com
///
/// Everything else (company, currency, tracking rules, geofence, hold reasons, service types, map tiles
/// and Firebase push settings) is configured in Odoo and downloaded by the app at sign-in.
/// Never put secrets in this file.
class AppConfig {
  AppConfig._();

  /// Placeholder shipped with the source code. While [siteUrl] still equals it, the sign-in screen
  /// shows a "Server address" field.
  static const String placeholderSiteUrl = 'https://your-odoo-website.com';

  /// Root address of your Odoo server, without a trailing slash.
  static const String siteUrl = String.fromEnvironment(
    'SITE_URL',
    defaultValue: 'https://your-odoo-website.com',
  );

  /// True when no real server address has been configured yet.
  static bool get isPlaceholderSite => normalizeUrl(siteUrl) == placeholderSiteUrl;

  /// Path of the field-service mobile API of the Odoo module.
  static const String apiPath = '/api/fsm/v1';

  /// Brand colour. The whole Material 3 colour scheme (light and dark) is generated from it.
  static const int seedColorValue = 0xFF0F766E;
  static const Color seedColor = Color(seedColorValue);

  /// Name shown in the app bar of the sign-in screen (the OS launcher label is set by tools/setup.dart).
  static const String defaultAppName = 'Field Service';

  /// Languages the app is translated to (see lib/l10n). Anything else falls back to English.
  static const List<String> supportedLanguages = ['en', 'ar'];

  // --- Development helpers (debug builds only, never set in a release build) ---
  /// `--dart-define=DEBUG_LOGIN=...` pre-fills the sign-in form while developing (typing on a simulator is awkward).
  static const String debugLogin = String.fromEnvironment('DEBUG_LOGIN');
  static const String debugPassword = String.fromEnvironment('DEBUG_PASSWORD');

  /// `--dart-define=DEBUG_SCAN_CODE=...` plays a barcode scan in the scanner screen (debug builds, no camera needed).
  static const String debugScanCode = String.fromEnvironment('DEBUG_SCAN_CODE');

  // --- Network ---
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 45);
  static const Duration sendTimeout = Duration(seconds: 90);

  // --- Sync ---
  /// Maximum number of operations pushed per request (the server accepts 200).
  static const int syncBatchSize = 50;

  /// Config is refreshed at every sign-in and at least this often.
  static const Duration configRefreshInterval = Duration(hours: 6);

  /// First retry delay after a failed push; doubles up to [syncBackoffMax] (with random jitter).
  static const Duration syncBackoffBase = Duration(seconds: 5);
  static const Duration syncBackoffMax = Duration(minutes: 10);

  /// A pending operation that failed this many times is parked as "rejected" for manual retry.
  static const int syncMaxAttempts = 12;

  /// Android/iOS periodic background sync (the OS decides the real interval, 15 minutes at best).
  static const Duration backgroundSyncInterval = Duration(minutes: 15);

  /// Used when the server does not send `sync.poll_interval_s`.
  static const int defaultPollIntervalSeconds = 120;

  /// Photo compression defaults when the server does not send `sync.photo_max_px` / `photo_quality`.
  static const int defaultPhotoMaxPx = 1600;
  static const int defaultPhotoQuality = 70;

  // --- Tracking ---
  /// Oldest points are dropped when the offline queue grows beyond this.
  static const int trackingQueueCap = 20000;
  static const int defaultTrackingBatchSize = 100;

  // --- Misc ---
  /// Fresh GPS fix wait time when an action needs a position.
  static const Duration gpsFixTimeout = Duration(seconds: 5);

  /// Name of the SQLite file inside the app documents folder.
  static const String databaseName = 'taqnix_fsm';

  /// Removes trailing slashes and whitespace.
  static String normalizeUrl(String url) => url.trim().replaceAll(RegExp(r'/+$'), '');
}
