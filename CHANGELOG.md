# Changelog

## 1.0.0

First release.

* Sign in with server address (or the default from `AppConfig.siteUrl` / `--dart-define=SITE_URL`), token in the secure storage, English and Arabic (RTL).
* Offline-first data layer (Drift / SQLite) with an outbox: every action is written locally first and pushed to `POST /sync` in order, in batches of up to 50,
  with exponential backoff and jitter, idempotent operation uuids, a "Sync issues" screen (retry / discard) and a status chip in the app bar.
* Server answers are merged by rules: assignment and state are server-authoritative, time, materials, photos, signature, notes and checklist are client-authoritative
  (pending local operations always win over older server data).
* Sync triggers: app start, resume, connectivity regained, after each local action, pull-to-refresh, periodic timer, push, background task (WorkManager / BGTaskScheduler).
* Jobs: Today / Upcoming / Offers / History, search, priority and service type colours, distance, pull-to-refresh, accept offers (`claim`).
* Job screen: customer card with call / WhatsApp / SMS / e-mail, map (OpenStreetMap) with navigation to Google Maps / Apple Maps / Waze, checklist, notes, history,
  one-tap status button with a local state machine, pause reasons, real-time work timer computed from events.
* Materials with offline product catalog, search, barcode / QR scanner, van stock hints and negative-stock rules.
* Photos (camera / gallery, compressed) and signature pad, all offline-capable with upload state badges.
* Completion screen with requirement checks, invoice create / post / send, invoice and service report PDF.
* Background GPS tracking (foreground service on Android, background location on iOS) with adaptive interval, low-battery mode, offline queue and diagnostics screen.
* Offline geofencing with dwell time and the actions `prompt`, `auto_arrived`, `auto_start`; reacts to server hints and `geofence_arrival` pushes.
* Optional push notifications through Firebase started at run time from the server config.
* Create jobs from the phone (`order_create`), including new customers, also offline.
* Settings: language, theme, sync now, sync issues, tracking diagnostics, clear local data, sign out with pending-data warning.
* `tools/setup.dart` for package id, name, colour, icon and server address.
