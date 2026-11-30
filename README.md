# Taqnix Field Service: offline-first Flutter app for technicians (Odoo 19)

> Free, open-source Flutter app (iOS and Android) for the **Taqnix Field Service Management** module for Odoo.
> Source code: MIT. The Odoo module it connects to is a separate paid product (`taqnix_fsm`).

| | |
|---|---|
| **You need** | the Taqnix Field Service Management Odoo module (`taqnix_fsm`) installed on your Odoo server |
| **Odoo module** | Odoo App Store: _link added after publishing_ , or [Taqnix store](https://shop.taqnix.com) |
| **Documentation (English)** | [._odoo-field-service-management-documentation.pdf](product-docs/._odoo-field-service-management-documentation.pdf) |
| **Documentation (Arabic)** | [._odoo-field-service-management-documentation-ar.pdf](product-docs/._odoo-field-service-management-documentation-ar.pdf) |
| **Screenshots** | [product-docs/screenshots](product-docs/screenshots) |
| **API contract** | [product-docs/API.md](product-docs/API.md) |
| **Flutter / Dart** | Flutter 3.41 or newer (Dart 3.11) |
| **Licence** | [MIT](LICENSE) (fonts: SIL OFL 1.1, see NOTICE where present) |

The app is tested against Odoo 19. The Odoo module also ships an Odoo 20 build; the app has not been run against Odoo 20.
Support and questions: open an issue on this repository.

---
A ready-to-build iOS and Android app for field-service technicians. It talks to the **Taqnix Field Service** Odoo module through the
mobile API under `/api/fsm/v1` (contract: `API.md` of the product). It keeps working without a connection: every action is saved on the
phone first and sent to Odoo as soon as there is a network. Everything the company configures in Odoo (currency, features, hold reasons, service
types, tracking rules, geofence, map tiles, push values) reaches the app at sign-in; no rebuild is needed.

## What you get

* **Sign in** with server address, login and password (token in the Keychain / Keystore). English and Arabic (RTL), selectable in Settings.
* **Jobs**: Today (grouped by state), Upcoming, Offers (pool / nearby jobs with distance and an Accept button), History. Search, priority, customer, address,
  time, distance, service type colour. Pull to refresh. Create a job from the phone (also offline).
* **Job screen**: customer with call / WhatsApp / SMS / e-mail, address with an OpenStreetMap map, "Navigate" (Google Maps, Apple Maps, Waze), instructions,
  checklist, notes, history, the big **one-tap status button** (Start travel > I have arrived > Start work > Complete), Pause with a reason sheet, Resume.
  A real-time **work timer** (computed from events, so exact offline and after a restart), planned vs worked time and the running estimate.
* **Materials**: search the offline catalog or scan a **barcode / QR code**, quantity stepper, billable switch, prices (if the server shows them), van stock hints and warnings.
* **Proof**: before / after photos (camera or gallery) with upload badges, **signature pad** with signer name.
* **Complete & invoice**: summary, requirement checks (signature, photos, checklist), create / post / send the invoice, view or share the invoice and the service report PDF.
* **Background GPS tracking** with adaptive interval, low-battery mode, offline queue and a diagnostics screen. **Offline geofencing**: arrival prompt or automatic
  status change.
* **Push notifications** (optional) through Firebase started at run time from the Odoo settings.
* **Sync issues** screen (retry or discard what the server refused), sync status chip in the app bar.

## Requirements

* Flutter 3.41 or newer (Dart 3.11). `flutter doctor` must be green for the platforms you build.
* An Odoo 19 server with the Taqnix Field Service module installed, reachable over **https** (http only for local tests).
* Android: Android Studio / SDK, JDK 17. iOS: a Mac with Xcode 26 and CocoaPods (set `LANG=en_US.UTF-8` for CocoaPods), an Apple Developer account for devices and the store.

## Folder map

```
lib/
  main.dart, app.dart               start-up, root widget (theme, language, long-lived services)
  core/
    constants/app_config.dart       THE place to configure (server address, brand colour, limits)
    api/                            Dio client (bearer token, Accept-Language, error mapping)
    db/                             Drift database (tables.dart, app_database.dart) and key/value store
    l10n/, theme/, router/          language and theme providers, Material 3 theme, go_router routes
    services/                       location, connectivity, notifications, push, background sync, files, images, documents
    providers.dart, service_providers.dart   Riverpod wiring
    utils/, widgets/                formatters, geo maths, launchers, shared widgets
  features/                         one folder per area, each with models / data / providers / screens / widgets
    session/  orders/  jobs/  job_detail/  materials/  proof/  completion/  sync/  tracking/  settings/  create_order/
  l10n/                             app_en.arb, app_ar.arb (all texts) + generated Dart
tools/setup.dart                    one-step branding and configuration script
tools/make_placeholder_icon.dart    draws the neutral placeholder icon (replace with your own artwork)
tool/fake_fsm_server.dart           DEV HELPER: tiny local fake of the API for trying the app without Odoo
assets/branding/                    icon.png, icon_foreground.png, splash.png
docs/native-setup.md                permissions, background location, Firebase, camera, signing
test/                               unit and widget tests (state machine, outbox, merge, sync, timer, geofence, tracking, screens)
```

## Architecture

```
 UI (screens, widgets: no business logic)
   │  ref.watch(StreamProvider)                      ▲ streams from the database
   ▼                                                 │
 Riverpod providers ──► Use cases (JobActions, MaterialsService, ArrivalCoordinator)
   │                                                 │
   ▼                                                 │
 Repositories (OrderRepository, CatalogRepository, TrackingRepository, OutboxRepository)
   │  every action = local change + outbox row, in ONE database transaction
   ▼
 Drift / SQLite  ◄── merge rules ◄── SyncEngine ──► ApiClient (Dio) ──► Odoo /api/fsm/v1
   ▲  outbox table (uuid, type, payload, status…)       ▲
   │                                                    └── triggers: start, resume, connectivity, after each action
 TrackingService (GPS, geofence) ─► tracking_points queue ─► TrackingUploader ─► POST /tracking/batch
```

The UI reads **only** from the database. A button press never waits for the network: it writes the new state (and an event with the GPS fix and the device time)
to the database and queues an operation. The sync engine sends the queue in order and merges the answer.

### Offline rules and conflict policy

* **Outbox**: every operation has a uuid (v4), a type (`transition`, `claim`, `material_set`, `photo_add`, `signature_set`, `notes_set`, `checklist_set`, `order_create`,
  `invoice`, `decline`), the device time, a status (`pending`, `sending`, `applied`, `rejected`, `conflict`), the number of attempts and the last error. The server never
  applies the same uuid twice, so a request that is repeated after a lost answer is harmless.
* **Order**: operations are sent in creation order, at most 50 per request. A network failure stops the run and keeps everything pending (no attempt counted); a server
  error (5xx, timeout, 429) schedules a retry with exponential backoff and jitter (5 s doubling up to 10 minutes); after 12 failures the operation is parked for manual retry.
  "Sync now" and pull-to-refresh ignore the backoff.
* **State and assignment: server-authoritative.** The state shown is the server state with my still-pending transitions applied on top. If the server refuses a transition the
  operation is parked as *rejected* / *conflict* (Settings > Sync issues, with the server message), the app shows the server state again and refetches the order.
  Orders the dispatcher took away (`removed_order_ids`) disappear; if I still have pending operations for them they stay, flagged, until I resolve them.
* **Field data: client-authoritative** (time from event times, materials by `line_uuid`, photos by `photo_uuid`, signature, notes, checklist): while an operation for a record is
  still in the outbox (also when it is parked as an issue) the server's version of that record is **never** written over the local one. After the server acknowledged
  it, the server copy is the truth again.
* **Time**: the work timer is derived from the order events (local events count immediately), falling back to the server time logs and then the server timer. Pausing offline stops the clock at once.
* **Claims** (accepting an offered job): optimistic "waiting for server"; the first technician wins, the others get `already_taken` (message, offer removed).
* **Offline-created jobs** have a negative local id; `order_create` is sent first, then the ids of later operations are rewritten to the real order id.
* **Files**: photos and signatures live as files in the app documents folder, are compressed to `sync.photo_max_px` / `photo_quality`, and are base64-encoded into the
  operation only when it is sent (a request never carries more than about 6 MB of images).
* **Catalog and van stock** come with `/sync` (`include_catalog` on the first sync, then incrementally with `catalog_cursor`, refreshed at least every 15 minutes).

## Quick start

```bash
flutter pub get
flutter run --dart-define=SITE_URL=https://odoo.example.com          # any device
flutter run --dart-define=SITE_URL=http://localhost:8187              # iOS simulator against a local Odoo
flutter run --dart-define=SITE_URL=http://10.0.2.2:8187               # Android emulator (the computer is 10.0.2.2)
```

Debug-only helpers (ignored in release builds): `--dart-define=DEBUG_LOGIN=...` and `--dart-define=DEBUG_PASSWORD=...` pre-fill the sign-in form, and
**Settings > Developer > Simulate offline** makes every request fail like a lost connection so you can test the offline behaviour with the server running.

No Odoo at hand? `dart run tool/fake_fsm_server.dart` starts a tiny fake API on port 8190 (login `tech@example.com` / `tech`). It is a development helper only, not part of the app.

## Configuration

1. **Server address**: `lib/core/constants/app_config.dart` (`siteUrl`). Use the setup script (below), edit the default, or pass
   `--dart-define=SITE_URL=...` for every build. While the default is still the placeholder, the sign-in screen shows a "Server address" field and remembers what the user typed.
2. **Brand colour**: `seedColorValue` in the same file (Material 3 light and dark schemes are generated from it).
3. **Everything else is in Odoo**: company and currency, features (signature / photo / checklist requirements, prices, invoice buttons, negative van stock, creating jobs),
   hold reasons, service types and checklists, tracking mode and intervals, geofence radius / dwell / action, sync interval, photo size, map tiles, Firebase values.
4. Limits that rarely change (batch size 50, tracking queue cap 20 000, backoff, timeouts) are constants in `AppConfig`.

### Setup script

```bash
dart run tools/setup.dart --url https://odoo.example.com --package com.acme.fieldservice \
    --name "Acme Field Service" --color "#0f766e" --icon ~/brand/icon-1024.png
flutter pub get
```

It validates the input, writes the server address and the brand colour into `app_config.dart`, sets the Android application id / namespace / Kotlin package / label, the iOS bundle id and
display name (and the background task identifier), and, with `--icon`, copies your PNG and regenerates the launcher icons and the native splash. `--name`, `--color` and `--icon`
are optional. It is safe to run again. The package name must be unique in the stores (lower case, at least two parts).

## Build for Android (Google Play)

1. Create a signing key once and **keep it safe**: see [docs/native-setup.md](docs/native-setup.md#signing), then create `android/key.properties`.
2. Raise `version:` in `pubspec.yaml` (`1.0.1+2`: the number after `+` must grow with every upload), then:

   ```bash
   flutter build appbundle --release --dart-define=SITE_URL=https://odoo.example.com
   ```
   Upload `build/app/outputs/bundle/release/app-release.aab`. Without `key.properties` the debug key signs the bundle (fine for tests, not for the store).
3. `flutter build apk --debug` gives a debug APK for quick installs.

## Build for iOS (App Store)

1. `open ios/Runner.xcworkspace`, choose your team in Runner > Signing & Capabilities. Add **Push Notifications** if you use push.
2. Create the app in App Store Connect with the same bundle id, then:

   ```bash
   flutter build ipa --release --dart-define=SITE_URL=https://odoo.example.com
   ```
3. For a simulator: `flutter build ios --simulator --debug`. CI check without a team: `flutter build ios --release --no-codesign`.
4. If CocoaPods cannot resolve a Firebase version run `pod repo update` (or `pod install --repo-update`) inside `ios/`, with `LANG=en_US.UTF-8`.

## Publishing hints

* **Google Play, Data safety form** (what the app sends to *your* Odoo server): **Location** (approximate and precise: yes, collected, not shared with third parties, used for app
  functionality and fleet / dispatch purposes, can be switched off by the employer), **Photos** (job photos), **Personal info** (name, e-mail, phone of customers shown on jobs), **App activity**
  (job status events), **Device or other IDs** (a random installation id and the push token). Data is encrypted in transit; users can request deletion through the company.
  Because of `ACCESS_BACKGROUND_LOCATION` you must also complete the *Permissions declaration form* and show the in-app disclosure (the rationale screen) in your review video.
* **Foreground service type `location`**: declare it in the Play Console (App content > Foreground service permissions) with the same explanation.
* **App Store, background location**: explain in the review notes that technicians are tracked only during work hours or while on a job, with a prominent explanation and the employer's privacy text. Suggested
  text is in [docs/native-setup.md](docs/native-setup.md#ios). Provide a demo technician account for the reviewer and a privacy policy URL.
* Check the usage-description texts in `ios/Runner/Info.plist` and the Arabic texts in `lib/l10n/app_ar.arb`.
* Test every feature in airplane mode before you release.

## Languages

English and Arabic ship with the app (`lib/l10n/app_en.arb`, `app_ar.arb`). The language follows the phone and can be changed in Settings. Texts coming from Odoo (hold reasons, service types, state labels of orders)
are translated by the server (`Accept-Language`). To add a language: copy `app_en.arb` to `app_xx.arb`, translate, add `xx` to `AppConfig.supportedLanguages`, run `flutter gen-l10n`.

## Tests

```bash
flutter analyze
flutter test
```

Covered: the state machine including requirement checks, outbox ordering / retry / idempotency, merge rules with pending operations, timer calculation across pauses, geofence arrival with dwell, order and config JSON
parsing with missing fields, the sync engine against a fake HTTP adapter (offline > online flush, batches of 50, rejected / conflict / duplicate, claims, offline-created orders, photos), the tracking queue (cap, batches, retries),
catalog search and stock rules, and widget tests of the jobs list, the job screen, the signature, photo, materials and scanner screens in English and Arabic.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| "Cannot reach the server" at sign-in | Check the address (https, no `/api/...`); on the Android emulator use `http://10.0.2.2:PORT`; release builds need https |
| "This address is not a Field Service server" | The module is not installed on that Odoo, or the address points to another site |
| "This account is not a field service technician" | The Odoo user needs the group *Field service: technician* |
| Jobs list is empty after sign-in | Pull down to sync; check Settings > Sync issues and the server's assignment of orders to this user |
| Offers tab is empty | Offers depend on the phone position: allow location (the server needs `location` to compute nearby jobs) |
| Status chip says "Offline" with a connection | The server is not reachable (VPN, certificate, wrong address). Pending items are kept and sent when it is back |
| A change is stuck in "Sync issues" | Read the server message; *Retry* sends it again, *Discard* restores the server version |
| Tracking does not start | Settings > Tracking diagnostics shows why (mode off, outside work hours, no permission, location services off) |
| No tracking in the background on Android | Choose "Allow all the time" and disable battery optimisation for the app |
| No push notifications | Firebase values missing or wrong in Odoo (the log says why), or the iOS Push Notifications capability is missing |
| iOS build: "CocoaPods could not find compatible versions" | `cd ios && LANG=en_US.UTF-8 pod install --repo-update` |
| iOS build: signing / entitlements error | Select your team; free accounts cannot use Push Notifications |
| Map tiles do not load | No connection, or the tile server in Odoo is wrong (`config.map.tile_url`); the rest of the app works offline |
| Scanner shows "camera not available" | Simulator or missing permission; type the code manually or grant the camera permission |
