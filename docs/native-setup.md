# Native setup: permissions, background location, push, camera, signing

The app builds and runs **without any of the optional parts**. Do the steps below for the features you switch on in
Odoo (Field Service > Settings). Values in `UPPER_CASE` are yours.

Everything that Odoo sends to the app at sign-in (`config` of `POST /auth/login`, refreshed every 6 hours) is described in the
API contract. The native side only needs the permissions and capabilities listed here.

| Feature | Android | iOS |
| --- | --- | --- |
| Location (distance, navigation) | `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` | `NSLocationWhenInUseUsageDescription` |
| Background tracking and arrival detection | `ACCESS_BACKGROUND_LOCATION`, foreground service of type `location` | `UIBackgroundModes: location`, `NSLocationAlwaysAndWhenInUseUsageDescription` |
| Background sync | WorkManager (no permission) | `UIBackgroundModes: fetch, processing`, `BGTaskSchedulerPermittedIdentifiers` |
| Photos and barcode scanner | `CAMERA` | `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription` |
| Push notifications | `POST_NOTIFICATIONS` (Android 13+) | Push Notifications capability |

All of these are already in the project (`android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist`). Check the texts
of the iOS usage descriptions: Apple reviewers read them.

---

## Location and background tracking

### How it works

* `geolocator` provides the position stream. The stream runs only while it is needed: tracking mode `on_job` (an order is
  `en_route`, `arrived` or `in_progress`), `on_shift` (inside the work hours of the server config, or a job is active), or
  while an order is `en_route` and the geofence is switched on (arrival detection works even when tracking is off).
* On **Android** the stream runs in a **foreground service** (type `location`) with a permanent notification, so the system keeps the app
  alive in the background. The notification text comes from the app texts (`trackingNotificationTitle` / `Text` in `lib/l10n`).
* On **iOS** the stream uses `allowBackgroundLocationUpdates` with the blue "location in use" indicator; it needs the
  `location` background mode and at least "While Using" permission (better: "Always").
* Points are written to the local database (`tracking_points`) and sent in batches of `config.tracking.batch_size`. The queue holds at
  most 20 000 points (oldest removed first). The periodic background task (WorkManager / BGTaskScheduler) flushes it too.
* Interval: `interval_moving_s` while moving, `interval_idle_s` while still (a heartbeat point is stored even when the phone does not
  move); below `low_battery_pct` (not charging) the frequency is halved.

### Android

Already done in the manifest:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_LOCATION" />
<service android:name="com.baseflow.geolocator.GeolocatorLocationService" android:foregroundServiceType="location" ... />
```

* Android 10+ asks for "Allow all the time" in a second step (system settings screen). The app shows its own explanation first
  (`/location-permission`), then asks.
* **Google Play**: apps that use background location must pass the *Permissions declaration form* and show a prominent in-app
  disclosure (the rationale screen is that disclosure; it also shows the privacy text from Odoo). Record a short video of the flow.
  See "Publishing" in the README for the texts.
* Battery optimisation of some vendors (Xiaomi, Huawei, Samsung "sleeping apps") can stop background work. Ask technicians to set the app to
  "No restrictions" (see https://dontkillmyapp.com).

### iOS

Already done in `Info.plist`:

* `NSLocationWhenInUseUsageDescription`, `NSLocationAlwaysAndWhenInUseUsageDescription`, `NSLocationAlwaysUsageDescription`
* `UIBackgroundModes`: `location`, `fetch`, `processing`, `remote-notification`

In Xcode (Runner > Signing & Capabilities) you can check *Background Modes* shows "Location updates", "Background fetch",
"Background processing" and "Remote notifications".

**Text for the App Store review notes (background location):**

> The app is used by field-service technicians of a company. Location is used while the technician is on a job or during
> the work hours configured by the employer, to show the way to the customer, to detect arrival at the job site (geofence) and to let the
> dispatcher assign the nearest technician. The employee is shown a clear explanation and can refuse; the employer's privacy text is shown
> on the same screen. Location is never shared with customers or advertisers.

The app never tracks outside the rules of the server (`tracking.mode`, `work_start`, `work_end`). "Always" permission is optional: with
"While Using" the app still tracks while it is on the screen or running in the background with the blue indicator.

---

## Background sync (WorkManager / BGTaskScheduler)

* Android: `workmanager` registers a periodic task (every 15 minutes at best, only with a network). Nothing to configure.
* iOS: the task identifier is `<bundle id>.sync`. It is listed in `Info.plist` (`BGTaskSchedulerPermittedIdentifiers`, built from
  `$(PRODUCT_BUNDLE_IDENTIFIER)`) and registered in `ios/Runner/AppDelegate.swift`. iOS decides when to run it (typically when the phone is
  charging or idle); it is not a replacement for opening the app. To test in the simulator use *Debug > Simulate Background Fetch* in Xcode.
* `tools/setup.dart` keeps these in sync when you change the bundle id.

---

## Push notifications (Firebase, optional)

Firebase is started **at run time** from `config.firebase` (set in Odoo: API key, project id, sender id, Android app id and iOS app id). Nothing is compiled
in: no `google-services.json`, no `GoogleService-Info.plist`. If a value is missing or the app id belongs to the other platform, push is simply off and
the app is not affected (see the console line `Firebase is not configured for ios in Odoo`).

1. console.firebase.google.com: create a project, add an **Android app** (your application id) and an **iOS app** (your bundle id).
2. Copy the values into Odoo: API key, project id, sender id, `android_app_id` (`1:123456789:android:abc...`) and `ios_app_id` (`1:123456789:ios:def...`).
3. Odoo needs a **service account key** (Firebase > Project settings > Service accounts) to send messages with the HTTP v1 API (see the Odoo module manual).
4. **iOS only**: in Xcode add the **Push Notifications** capability (and *Background Modes > Remote notifications*), then upload an APNs
   authentication key (.p8) to Firebase (Project settings > Cloud Messaging). Without the capability iOS never delivers pushes. (Free developer accounts cannot add it.)
5. **Android 13+**: the notification permission is requested after sign-in.

The data payload of a message is `{"type": "job_assigned|job_offered|job_updated|job_cancelled|geofence_arrival|message", "order_id": "12"}`.
The app answers every push by syncing; tapping a notification opens the job.

---

## Camera, photo library and barcode scanner

* Photos: `image_picker` (camera and gallery). Pictures are resized to `config.sync.photo_max_px` and compressed to `photo_quality`
  before they are stored for upload.
* Scanner: `mobile_scanner` (ML Kit on Android, Apple Vision on iOS). iOS needs `NSCameraUsageDescription` (present). The simulator has no camera: the
  scanner screen then shows the manual code entry only.
* Android: `CAMERA` is requested when the scanner or the camera is opened. The `uses-feature` entries are not `required`, so tablets without a camera still install it.

---

## Maps

OpenStreetMap tiles (`config.map.tile_url`, attribution shown on the map). The public OSM tile server is meant for light use: for many technicians
use a commercial tile provider or your own tile server and set its URL and attribution in Odoo. Tiles are cached in memory only (jobs lists and data work offline; the map
needs a connection).

---

## Cleartext traffic (http)

Release builds only allow `https://`. **Debug** builds on Android allow plain `http://` (a debug-only manifest, `android/app/src/debug/AndroidManifest.xml`) and iOS allows
`http://localhost` (`NSAllowsLocalNetworking`), so a local Odoo works while developing. For a real server use https.

---

## Signing

### Android

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Create `android/key.properties` (it is git-ignored):

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=/Users/you/upload-keystore.jks
```

`android/app/build.gradle.kts` signs the release build with it when the file exists; otherwise with the debug key (so `flutter build appbundle --release` works for testing).
Use Play App Signing and keep the upload key safe.

### iOS

`open ios/Runner.xcworkspace`, select your team under Runner > Signing & Capabilities, then `flutter build ipa --release`.
`flutter build ios --release --no-codesign` builds without a team (for CI checks).

---

## Application id / bundle id

Run `dart run tools/setup.dart --url ... --package com.acme.fieldservice` (see README). It changes `applicationId`, `namespace`, the Kotlin package folder, the iOS bundle id,
the background task identifier and the launcher name in one go.
